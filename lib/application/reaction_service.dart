import 'package:drift/drift.dart';
import 'package:stowstacksend/domain/pending_reaction.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:uuid/uuid.dart';

/// リアクションの送信キュー（design §8.2 / §9.10）。
///
/// 下書きと同じく、状態の遷移は `SyncOrchestrator` だけが書く。
/// ただし `enqueue` は「同じノートへの指示を 1 行に畳む」ために UI から
/// 直接呼ばれる（部分一意索引のアプリ側の保証）。
class ReactionService {
  ReactionService({required this.db, Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase db;
  final Uuid _uuid;
  final DateTime Function() _now;

  int get _nowMs => _now().millisecondsSinceEpoch;

  Future<PendingReactionRow?> find(String id) => (db.select(
    db.pendingReactions,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// アカウントのキュー。古い順。取り消した行は出さない。
  Future<List<PendingReactionRow>> listFor(String accountId) =>
      (db.select(db.pendingReactions)
            ..where(
              (t) =>
                  t.accountId.equals(accountId) &
                  t.state.equals(PendingReactionState.canceled.wire).not(),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  /// まだ送っていない行。`(accountId, noteId)` の一意制約の対象。
  Future<PendingReactionRow?> activeFor(String accountId, String noteId) =>
      (db.select(db.pendingReactions)..where(
            (t) =>
                t.accountId.equals(accountId) &
                t.noteId.equals(noteId) &
                t.state.equals(PendingReactionState.canceled.wire).not(),
          ))
          .getSingleOrNull();

  /// 指示を積む。同じノートに前の行があれば 1 行に畳む（design §8.2）。
  ///
  /// 送信中に届いた指示は反映しない。1 リクエストの間だけの窓で、ここで
  /// 操作を差し替えると、飛んでいる create が成功したあとに `sent` で
  /// 上書きされ、指示が消えるため。ピッカー側で送信中は触らせない。
  Future<PendingReactionRow> enqueue({
    required String accountId,
    required String noteId,
    required ReactionOperation operation,
    String? reaction,
  }) async {
    if (operation.requiresReaction && (reaction == null || reaction.isEmpty)) {
      throw ArgumentError.value(
        reaction,
        'reaction',
        '${operation.wire} にはリアクションが要ります',
      );
    }

    final existing = await activeFor(accountId, noteId);
    if (existing == null) {
      final id = _uuid.v4();
      final now = _nowMs;
      await db
          .into(db.pendingReactions)
          .insert(
            PendingReactionsCompanion.insert(
              id: id,
              accountId: accountId,
              noteId: noteId,
              reaction: Value(reaction),
              operation: Value(operation.wire),
              state: PendingReactionState.queued.wire,
              createdAt: now,
              updatedAt: now,
            ),
          );
      return (await find(id))!;
    }

    if (PendingReactionState.fromWire(existing.state) ==
        PendingReactionState.sending) {
      return existing;
    }

    final merged = mergeReactionRequest(
      existingOperation: ReactionOperation.fromWire(existing.operation),
      existingReaction: existing.reaction,
      operation: operation,
      reaction: reaction,
    );
    if (merged.isNoop) {
      return existing;
    }

    await (db.update(
      db.pendingReactions,
    )..where((t) => t.id.equals(existing.id))).write(
      PendingReactionsCompanion(
        operation: Value(merged.operation.wire),
        reaction: Value(merged.reaction),
        state: Value(PendingReactionState.queued.wire),
        attemptCount: const Value(0),
        nextAttemptAt: const Value(null),
        lastErrorCode: const Value(null),
        lastErrorMessage: const Value(null),
        updatedAt: Value(_nowMs),
      ),
    );
    return (await find(existing.id))!;
  }

  /// 送るべき 1 件。古い順。バックオフ中と取り消しは返さない。
  ///
  /// [excludedAccountIds] は再認証待ちで止めているアカウント。
  Future<PendingReactionRow?> nextQueued({
    required int now,
    Set<String> excludedAccountIds = const <String>{},
  }) async {
    final query = db.select(db.pendingReactions)
      ..where(
        (t) =>
            t.state.equals(PendingReactionState.queued.wire) &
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

  Future<void> markSending(String id, {required int now}) async {
    await (db.update(db.pendingReactions)..where((t) => t.id.equals(id))).write(
      PendingReactionsCompanion(
        state: Value(PendingReactionState.sending.wire),
        updatedAt: Value(now),
      ),
    );
  }

  /// 送信成功。飛んでいる間に取り消されていたら、そのまま残す。
  Future<void> markSent(String id, {required int sentAt}) async {
    await (db.update(db.pendingReactions)..where(
          (t) =>
              t.id.equals(id) &
              t.state.equals(PendingReactionState.sending.wire),
        ))
        .write(
          PendingReactionsCompanion(
            state: Value(PendingReactionState.sent.wire),
            sentAt: Value(sentAt),
            nextAttemptAt: const Value(null),
            lastErrorCode: const Value(null),
            lastErrorMessage: const Value(null),
            updatedAt: Value(sentAt),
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
    await (db.update(db.pendingReactions)..where((t) => t.id.equals(id))).write(
      PendingReactionsCompanion(
        state: Value(PendingReactionState.queued.wire),
        attemptCount: Value(attemptCount),
        nextAttemptAt: Value(nextAttemptAt),
        lastErrorCode: Value(errorCode),
        lastErrorMessage: Value(errorMessage),
        updatedAt: Value(_nowMs),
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
    await (db.update(db.pendingReactions)..where((t) => t.id.equals(id))).write(
      PendingReactionsCompanion(
        state: Value(PendingReactionState.failed.wire),
        attemptCount: Value(attemptCount),
        nextAttemptAt: const Value(null),
        lastErrorCode: Value(errorCode),
        lastErrorMessage: Value(errorMessage),
        updatedAt: Value(_nowMs),
      ),
    );
  }

  /// 認証が通らない。このアカウントのキューは人が直すまで止める。
  Future<void> markBlocked(
    String id, {
    String? errorCode,
    String? errorMessage,
  }) async {
    await (db.update(db.pendingReactions)..where((t) => t.id.equals(id))).write(
      PendingReactionsCompanion(
        state: Value(PendingReactionState.blocked.wire),
        nextAttemptAt: const Value(null),
        lastErrorCode: Value(errorCode),
        lastErrorMessage: Value(errorMessage),
        updatedAt: Value(_nowMs),
      ),
    );
  }

  /// ユーザーの取り消し。以後は送らない（design §8.2）。
  ///
  /// `blocked` の行もここから戻せるように、試行回数はそのまま残す。
  Future<void> cancel(String id) async {
    await (db.update(db.pendingReactions)..where(
          (t) =>
              t.id.equals(id) &
              t.state.equals(PendingReactionState.sent.wire).not() &
              t.state.equals(PendingReactionState.canceled.wire).not(),
        ))
        .write(
          PendingReactionsCompanion(
            state: Value(PendingReactionState.canceled.wire),
            nextAttemptAt: const Value(null),
            updatedAt: Value(_nowMs),
          ),
        );
  }

  /// 手動の再試行。失敗回数を 0 に戻して `queued` にする。
  Future<void> markQueued(String id, {bool resetAttempts = false}) async {
    await (db.update(db.pendingReactions)..where((t) => t.id.equals(id))).write(
      PendingReactionsCompanion(
        state: Value(PendingReactionState.queued.wire),
        nextAttemptAt: const Value(null),
        lastErrorCode: const Value(null),
        lastErrorMessage: const Value(null),
        attemptCount: resetAttempts ? const Value(0) : const Value.absent(),
        updatedAt: Value(_nowMs),
      ),
    );
  }

  /// `blocked` の行があるアカウント。キューから外す。
  Future<Set<String>> blockedAccountIds() async {
    final query = db.selectOnly(db.pendingReactions, distinct: true)
      ..addColumns([db.pendingReactions.accountId])
      ..where(
        db.pendingReactions.state.equals(PendingReactionState.blocked.wire),
      );
    final rows = await query.get();
    return rows
        .map((row) => row.read(db.pendingReactions.accountId))
        .whereType<String>()
        .toSet();
  }

  /// 送信中で落ちた行を `queued` に戻す（起動時、design §8.2）。
  ///
  /// `ALREADY_REACTED` を成功として扱うので、送り直しても二重にならない。
  Future<int> recoverInterrupted() async {
    return (db.update(
      db.pendingReactions,
    )..where((t) => t.state.equals(PendingReactionState.sending.wire))).write(
      PendingReactionsCompanion(
        state: Value(PendingReactionState.queued.wire),
        updatedAt: Value(_nowMs),
      ),
    );
  }

  /// まだ送っていない行の数。送信済みと取り消しは数えない。
  Future<int> countPending(String accountId) async {
    final count = db.pendingReactions.id.count();
    final query = db.selectOnly(db.pendingReactions)
      ..addColumns([count])
      ..where(
        db.pendingReactions.accountId.equals(accountId) &
            db.pendingReactions.state.isNotIn(<String>[
              PendingReactionState.sent.wire,
              PendingReactionState.canceled.wire,
            ]),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// 送信待ちの数（バナー用）。
  Future<int> countQueued(String accountId) async {
    final count = db.pendingReactions.id.count();
    final query = db.selectOnly(db.pendingReactions)
      ..addColumns([count])
      ..where(
        db.pendingReactions.accountId.equals(accountId) &
            db.pendingReactions.state.equals(PendingReactionState.queued.wire),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// 送信済みで [epochMillis] より古い行を消す。取り消しも同じように掃除する。
  Future<int> deleteFinishedBefore(int epochMillis) async {
    return (db.delete(db.pendingReactions)..where(
          (t) =>
              (t.state.equals(PendingReactionState.sent.wire) |
                  t.state.equals(PendingReactionState.canceled.wire)) &
              t.updatedAt.isSmallerOrEqualValue(epochMillis),
        ))
        .go();
  }
}
