import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// 追加済みの Misskey アカウント。
///
/// トークンはここには置かない。`tokenRef` のキーで secure storage から引く。
@DataClassName('AccountRow')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get host => text()();
  TextColumn get userId => text()();
  TextColumn get username => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get tokenRef => text()();
  IntColumn get addedAt => integer()();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'accounts';
}

@DriftDatabase(tables: [Accounts])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'stow_stack_send'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}
