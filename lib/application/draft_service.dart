import 'package:drift/drift.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:uuid/uuid.dart';

/// 端末内の下書き。サーバーへは送らない。
class DraftService {
  DraftService({required this.db, Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final Uuid _uuid;

  Future<List<DraftRow>> listFor(String accountId) =>
      (db.select(db.drafts)
            ..where((t) => t.accountId.equals(accountId))
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.updatedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .get();

  Future<DraftRow?> find(String id) =>
      (db.select(db.drafts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> countFor(String accountId) async {
    final count = db.drafts.id.count();
    final query = db.selectOnly(db.drafts)
      ..addColumns([count])
      ..where(db.drafts.accountId.equals(accountId));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<DraftRow> create({
    required String accountId,
    String text = '',
    String? cw,
    DraftVisibility visibility = DraftVisibility.public,
    bool localOnly = false,
    String? replyId,
    String? renoteId,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db
        .into(db.drafts)
        .insert(
          DraftsCompanion.insert(
            id: id,
            accountId: accountId,
            body: Value(text),
            cw: Value(cw),
            visibility: Value(visibility.wire),
            localOnly: Value(localOnly),
            replyId: Value(replyId),
            renoteId: Value(renoteId),
            createdAt: now,
            updatedAt: now,
            state: Value(DraftState.local.wire),
          ),
        );
    return (await find(id))!;
  }

  /// 本文などを差し替える。`null` は「変更しない」ではなく「消す」として扱う。
  Future<void> update(
    String id, {
    required String text,
    String? cw,
    required DraftVisibility visibility,
    required bool localOnly,
  }) async {
    await (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(
        body: Value(text),
        cw: Value(cw),
        visibility: Value(visibility.wire),
        localOnly: Value(localOnly),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> delete(String id) async {
    await (db.delete(db.drafts)..where((t) => t.id.equals(id))).go();
  }

  // ここから同期キュー（design §3.2 / §3.5）。
  //
  // 状態の遷移は SyncOrchestrator だけが書く。UI とテストは読むだけ。

  /// 送るべき 1 件。`updatedAt` の古い順。
  ///
  /// [excludedAccountIds] は再認証待ちで止めているアカウント。
  /// [now] より後にしてあるもの（バックオフ中）は返さない。
  Future<DraftRow?> nextQueued({
    required int now,
    Set<String> excludedAccountIds = const <String>{},
  }) async {
    final query = db.select(db.drafts)
      ..where(
        (t) =>
            t.state.equals(DraftState.queued.wire) &
            (t.nextAttemptAt.isNull() |
                t.nextAttemptAt.isSmallerOrEqualValue(now)),
      )
      ..orderBy([(t) => OrderingTerm(expression: t.updatedAt)])
      ..limit(1);
    if (excludedAccountIds.isNotEmpty) {
      query.where((t) => t.accountId.isNotIn(excludedAccountIds));
    }
    return query.getSingleOrNull();
  }

  /// 送信指示を受けて `queued` にする。`nextAttemptAt` は消す。
  ///
  /// [resetAttempts] はユーザーの手動再試行。失敗回数を 0 に戻す。
  Future<void> markQueued(
    String id, {
    bool resetAttempts = false,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(
        state: Value(DraftState.queued.wire),
        queuedAt: Value(now),
        nextAttemptAt: const Value(null),
        lastErrorCode: const Value(null),
        lastErrorMessage: const Value(null),
        attemptCount: resetAttempts ? const Value(0) : const Value.absent(),
      ),
    );
  }

  Future<void> markSending(String id, {required int now}) async {
    await (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(
        state: Value(DraftState.sending.wire),
        sendingStartedAt: Value(now),
      ),
    );
  }

  Future<void> markSent(
    String id, {
    required String noteId,
    required int sentAt,
  }) async {
    await (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(
        state: Value(DraftState.sent.wire),
        sentNoteId: Value(noteId),
        sentAt: Value(sentAt),
        nextAttemptAt: const Value(null),
        lastErrorCode: const Value(null),
        lastErrorMessage: const Value(null),
      ),
    );
  }

  /// 一時的な失敗。`queued` に戻して [nextAttemptAt] まで待つ。
  Future<void> markRetry(
    String id, {
    required int attemptCount,
    required int nextAttemptAt,
    String? errorCode,
    String? errorMessage,
  }) async {
    await (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(
        state: Value(DraftState.queued.wire),
        attemptCount: Value(attemptCount),
        nextAttemptAt: Value(nextAttemptAt),
        lastErrorCode: Value(errorCode),
        lastErrorMessage: Value(errorMessage),
      ),
    );
  }

  /// 諦める。再試行しない。
  Future<void> markFailed(
    String id, {
    required int attemptCount,
    String? errorCode,
    String? errorMessage,
  }) async {
    await (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(
        state: Value(DraftState.failed.wire),
        attemptCount: Value(attemptCount),
        nextAttemptAt: const Value(null),
        lastErrorCode: Value(errorCode),
        lastErrorMessage: Value(errorMessage),
      ),
    );
  }

  /// 認証が通らない。このアカウントのキューは人が直すまで止める。
  Future<void> markBlocked(
    String id, {
    String? errorCode,
    String? errorMessage,
  }) async {
    await (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(
        state: Value(DraftState.blocked.wire),
        nextAttemptAt: const Value(null),
        lastErrorCode: Value(errorCode),
        lastErrorMessage: Value(errorMessage),
      ),
    );
  }

  /// `blocked` の行があるアカウント。キューから外す。
  Future<Set<String>> blockedAccountIds() async {
    final query = db.selectOnly(db.drafts, distinct: true)
      ..addColumns([db.drafts.accountId])
      ..where(db.drafts.state.equals(DraftState.blocked.wire));
    final rows = await query.get();
    return rows
        .map((row) => row.read(db.drafts.accountId))
        .whereType<String>()
        .toSet();
  }

  /// 送信途中で落ちた行を `queued` に戻す（起動時、design §3.2）。
  Future<int> recoverInterrupted() async {
    return (db.update(db.drafts)
          ..where((t) => t.state.equals(DraftState.sending.wire)))
        .write(
          DraftsCompanion(
            state: Value(DraftState.queued.wire),
            sendingStartedAt: const Value(null),
          ),
        );
  }

  Future<int> countQueued(String accountId) async {
    final count = db.drafts.id.count();
    final query = db.selectOnly(db.drafts)
      ..addColumns([count])
      ..where(
        db.drafts.accountId.equals(accountId) &
            db.drafts.state.equals(DraftState.queued.wire),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }
}
