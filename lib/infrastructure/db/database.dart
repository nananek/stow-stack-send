import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// 追加済みの Misskey アカウント。
///
/// トークンはここには置かない。`tokenRef` のキーで secure storage から引く。
/// `isPrimary` は「いま選んでいるアカウント」の 1 行だけが true。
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

/// 端末にだけ置く下書き。
///
/// サーバーの下書き API は使わない。`state` は design §3.2 の状態機械に従う
/// （M1 では `local` しか作らない）。
@DataClassName('DraftRow')
@TableIndex(name: 'drafts_by_account', columns: {#accountId, #updatedAt})
class Drafts extends Table {
  TextColumn get id => text()();
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get body => text().withDefault(const Constant('')).named('text')();
  TextColumn get cw => text().nullable()();
  TextColumn get visibility => text().withDefault(const Constant('public'))();
  BoolColumn get localOnly => boolean().withDefault(const Constant(false))();
  TextColumn get replyId => text().nullable()();
  TextColumn get renoteId => text().nullable()();
  TextColumn get localTag => text().nullable()();

  /// `[{ localPath, mime, driveFileId?, isSensitive?, alt? }]`
  TextColumn get mediaJson => text().withDefault(const Constant('[]'))();
  TextColumn get state => text().withDefault(const Constant('local'))();
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get lastErrorMessage => text().nullable()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  IntColumn get nextAttemptAt => integer().nullable()();
  TextColumn get sentNoteId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get queuedAt => integer().nullable()();
  IntColumn get sendingStartedAt => integer().nullable()();
  IntColumn get sentAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'drafts';
}

/// アプリの設定。行は 1 つだけ（id = 1）で、未保存なら既定値を使う。
@DataClassName('SettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get defaultVisibility =>
      text().withDefault(const Constant('public'))();
  BoolColumn get defaultLocalOnly =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'settings';
}

@DriftDatabase(tables: [Accounts, Drafts, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'stow_stack_send'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(drafts);
      }
      if (from < 3) {
        await m.createTable(appSettings);
      }
      if (from == 3) {
        // v3 で作った settings に列を足す。v2 から来た場合は表ごと新しく作られる。
        await m.addColumn(appSettings, appSettings.defaultLocalOnly);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
