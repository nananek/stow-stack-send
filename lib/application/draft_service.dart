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
}
