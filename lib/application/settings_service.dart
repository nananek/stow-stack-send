import 'package:drift/drift.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

/// アプリの設定。標準の公開範囲と、通知の表示（design §6.3 / §6.5）。
class SettingsService {
  SettingsService(this._db);

  final AppDatabase _db;

  /// 1 行だけ持つ。未保存なら既定値。
  static const _rowId = 1;

  /// リアクションのクールタイムの既定（design §6.2）。
  static const Duration defaultCooldown = Duration(minutes: 15);

  Future<SettingsRow?> _row() => (_db.select(
    _db.appSettings,
  )..where((t) => t.id.equals(_rowId))).getSingleOrNull();

  Future<DraftVisibility> defaultVisibility() async =>
      DraftVisibility.fromWire((await _row())?.defaultVisibility);

  Future<bool> defaultLocalOnly() async => (await _row())?.defaultLocalOnly ?? false;

  /// 「リアクションと返信」の通知。既定はオン（design §6.1）。
  Future<bool> reactionsEnabled() async => (await _row())?.reactionsEnabled ?? true;

  /// リアクションの表示ポリシー。既定は `mutual`（design §6.3）。
  Future<ReactionDisplayPolicy> reactionDisplayPolicy() async =>
      ReactionDisplayPolicy.fromWire((await _row())?.reactionDisplayPolicy);

  /// 下書きスタックの通知。既定はオン（design §6.1）。
  Future<bool> draftStackEnabled() async =>
      (await _row())?.draftStackEnabled ?? true;

  Future<void> setDefaultLocalOnly({required bool value}) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            id: const Value(_rowId),
            defaultLocalOnly: Value(value),
          ),
        );
  }

  Future<void> setDefaultVisibility(DraftVisibility value) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            id: const Value(_rowId),
            defaultVisibility: Value(value.wire),
          ),
        );
  }

  Future<void> setReactionsEnabled({required bool value}) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            id: const Value(_rowId),
            reactionsEnabled: Value(value),
          ),
        );
  }

  Future<void> setReactionDisplayPolicy(ReactionDisplayPolicy value) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            id: const Value(_rowId),
            reactionDisplayPolicy: Value(value.wire),
          ),
        );
  }

  Future<void> setDraftStackEnabled({required bool value}) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            id: const Value(_rowId),
            draftStackEnabled: Value(value),
          ),
        );
  }
}
