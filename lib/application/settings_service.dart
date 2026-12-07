import 'package:drift/drift.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

/// アプリの設定。いまは標準公開範囲だけ。
class SettingsService {
  SettingsService(this._db);

  final AppDatabase _db;

  /// 1 行だけ持つ。未保存なら既定値（公開）。
  static const _rowId = 1;

  Future<DraftVisibility> defaultVisibility() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    return DraftVisibility.fromWire(row?.defaultVisibility);
  }

  Future<bool> defaultLocalOnly() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    return row?.defaultLocalOnly ?? false;
  }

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
}
