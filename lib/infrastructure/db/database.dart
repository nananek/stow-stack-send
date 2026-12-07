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

  /// 通知の取得カーソル（design §2.1）。ms。
  ///
  /// 追加時に `now` を入れ、以降は取得が終わるたびに進める。null は
  /// 「まだ 1 度も取っていない」で、初回は `now` を入れて過去を遡らない。
  IntColumn get lastNotificationFetchedAt => integer().nullable()();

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

/// 受けた通知。`reaction` / `reply` / `quote` の 3 型だけを入れる
/// （design §2.2、その他は取得もしない）。
///
/// `(accountId, notificationId)` の一意制約で重複を排除する（design §2.1）。
/// 同じ通知をもう一度取っても行は増えない。
///
/// `myNoteId` は通知をまとめる単位（design §6.1）。reaction は `note.id`、
/// reply は `note.replyId`、quote は `note.renoteId`。どれも取れない通知は
/// 保存しない。
@DataClassName('NotificationRow')
@TableIndex(
  name: 'notifications_unique',
  columns: {#accountId, #notificationId},
  unique: true,
)
@TableIndex(
  name: 'notifications_by_note',
  columns: {#accountId, #myNoteId, #createdAt},
)
class Notifications extends Table {
  TextColumn get id => text()();
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get notificationId => text()();
  TextColumn get type => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get noteId => text().nullable()();
  TextColumn get myNoteId => text().nullable()();
  TextColumn get reaction => text().nullable()();

  /// `i/notifications` の 1 件をそのまま。返信・引用の本文や CW を読む。
  TextColumn get payloadJson => text()();

  /// 通知の時刻（ms）。サーバーの `createdAt`。
  IntColumn get createdAt => integer()();

  /// 端末に取り込んだ時刻（ms）。
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'notifications';
}

/// 相手とのフォロー関係のキャッシュ（design §6.4 / §9.6）。TTL は 24 時間。
///
/// `users/relation` を叩くたびに上書きする。ブロックは表示ポリシーで常に除外する。
@DataClassName('RelationRow')
class Relations extends Table {
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get userId => text()();
  BoolColumn get isFollowing => boolean().withDefault(const Constant(false))();
  BoolColumn get isFollowed => boolean().withDefault(const Constant(false))();
  BoolColumn get isBlocking => boolean().withDefault(const Constant(false))();
  BoolColumn get isBlocked => boolean().withDefault(const Constant(false))();

  /// 取得した時刻（ms）。24 時間を過ぎたら取り直す。
  IntColumn get cachedAt => integer()();

  @override
  Set<Column> get primaryKey => {accountId, userId};

  @override
  String get tableName => 'relations';
}

@DriftDatabase(
  tables: [Accounts, Drafts, AppSettings, Notifications, Relations],
)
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
      if (from < 4) {
        // 追加したアカウントは `now` から始めるので、既存行は null のままでよい
        // （初回の取得で now が入り、過去の通知は遡らない。design §2.1）。
        await m.addColumn(accounts, accounts.lastNotificationFetchedAt);
        await m.createTable(notifications);
        await m.createTable(relations);
        // createTable は索引までは作らない。@TableIndex ぶんを明示的に作る。
        await m.create(notificationsUnique);
        await m.create(notificationsByNote);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
