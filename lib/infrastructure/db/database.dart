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

  /// 最後に投稿が成功した時刻（ms）。リアクションのクールタイムの起点
  /// （design §6.2 / §9.3）。返信・引用など `notes/create` の成功でだけ進む。
  IntColumn get lastPostedAt => integer().nullable()();

  /// `lastPostedAt + cooldown` のキャッシュ（design §9.3）。無くてもよい。
  /// 値が入っていれば [lastPostedAt] より優先する。
  IntColumn get cooldownUntil => integer().nullable()();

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

  /// 「リアクションと返信」の通知（design §6.1）。既定はオン。
  BoolColumn get reactionsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// リアクションの表示ポリシー。`ReactionDisplayPolicy.wire`（design §6.3）。
  TextColumn get reactionDisplayPolicy =>
      text().withDefault(const Constant('mutual'))();

  /// 下書きスタックの通知（design §6.1）。既定はオン。
  BoolColumn get draftStackEnabled =>
      boolean().withDefault(const Constant(true))();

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

  /// 通知として出した時刻（ms）。null はまだ出していない（design §6.2）。
  /// 同じノートの追加分は、これが null の行だけを見て次のポーリングで更新する。
  IntColumn get notifiedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'notifications';
}

/// ノート単位の通知の状態（design §9.9）。
///
/// Android の通知 ID は 32bit なので、ハッシュではなくこの表で安定した ID を
/// 払い出す。同じノートへの追加は同じ [androidId] の通知を更新する。
@DataClassName('NoteNotificationRow')
@TableIndex(
  name: 'note_notifications_android',
  columns: {#androidId},
  unique: true,
)
class NoteNotifications extends Table {
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get myNoteId => text()();
  IntColumn get androidId => integer()();

  /// 最後に通知を出した（更新した）時刻（ms）。
  IntColumn get lastNotifiedAt => integer()();

  /// 直近の通知で「非表示」と数えたリアクションの件数（design §6.3）。
  IntColumn get hiddenReactionCount =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {accountId, myNoteId};

  @override
  String get tableName => 'note_notifications';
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

/// 後追いプローブを実行した印（design §7.1 / §9.5）。
///
/// 成功したプローブだけ [probedAt] を立てる。通信エラー・5xx では立てず、
/// 次の Wi-Fi で同じノートをもう一度探す。
@DataClassName('NoteProbeStateRow')
class NoteProbeStates extends Table {
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get myNoteId => text()();

  /// プローブが成功した時刻（ms）。立っていれば再実行しない。
  IntColumn get probedAt => integer()();

  @override
  Set<Column> get primaryKey => {accountId, myNoteId};

  @override
  String get tableName => 'note_probe_state';
}

/// プローブで一度拾ったノート（design §7.5 / §9.8）。
///
/// 別の自分のノートのプローブで同じノートを二重に載せないための重複排除。
@DataClassName('SeenNoteRow')
class SeenNotes extends Table {
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get noteId => text()();
  IntColumn get firstSeenAt => integer()();

  @override
  Set<Column> get primaryKey => {accountId, noteId};

  @override
  String get tableName => 'seen_notes';
}

/// インスタンスのカスタム絵文字（リアクションの表示用）。TTL は 24 時間。
///
/// `:name:` のリアクションを画像で出すために使う。オフラインでも前回の一覧を使う。
@DataClassName('CustomEmojiRow')
class CustomEmojis extends Table {
  TextColumn get host => text()();
  TextColumn get name => text()();
  TextColumn get url => text()();
  IntColumn get cachedAt => integer()();

  @override
  Set<Column> get primaryKey => {host, name};

  @override
  String get tableName => 'custom_emojis';
}

/// まだ送っていないリアクション（design §8.2 / §9.10）。
///
/// 下書きとは別の表にし、Wi-Fi ゲートと送信順序だけを共有する。
/// `(accountId, noteId)` は「取り消していない行」だけ一意。SQLite の部分索引は
/// `@TableIndex` で `WHERE` を書けないので、索引はマイグレーション側の
/// `customStatement` で作り、同じ組を畳むのは `ReactionService.enqueue`。
@TableIndex(
  name: 'pending_reactions_by_account',
  columns: {#accountId, #state, #updatedAt},
)
@DataClassName('PendingReactionRow')
class PendingReactions extends Table {
  TextColumn get id => text()();
  TextColumn get accountId =>
      text().references(Accounts, #id, onDelete: KeyAction.cascade)();
  TextColumn get noteId => text()();

  /// `:name:` を含むリアクション。`remove` のときは null。
  TextColumn get reaction => text().nullable()();

  /// `add` | `replace` | `remove`（`ReactionOperation`）。
  TextColumn get operation => text().withDefault(const Constant('add'))();

  /// `queued` | `sending` | `sent` | `failed` | `blocked` | `canceled`。
  TextColumn get state => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  IntColumn get nextAttemptAt => integer().nullable()();
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get lastErrorMessage => text().nullable()();
  IntColumn get sentAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'pending_reactions';
}

/// `(accountId, noteId)` を「取り消していない行」だけで一意にする部分索引。
///
/// Drift の `@TableIndex` は `WHERE` を表現できないため、注釈ではなく
/// `customStatement` で作る（design §8.2）。新規作成と移行の両方で呼ぶ。
const String pendingReactionsNoteIndex =
    'CREATE UNIQUE INDEX IF NOT EXISTS pending_reactions_note '
    'ON pending_reactions (account_id, note_id) '
    "WHERE state != 'canceled'";

@DriftDatabase(
  tables: [
    Accounts,
    Drafts,
    AppSettings,
    Notifications,
    Relations,
    NoteNotifications,
    NoteProbeStates,
    SeenNotes,
    CustomEmojis,
    PendingReactions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'stow_stack_send'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // createAll は @TableIndex までは作るが、部分索引は表現できない。
      await customStatement(pendingReactionsNoteIndex);
    },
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
      if (from == 4) {
        // v4 で作った notifications に列を足す。v3 以前から来た場合は
        // createTable が現在の定義（notifiedAt 込み）で作るので足さない。
        await m.addColumn(notifications, notifications.notifiedAt);
      }
      if (from < 5) {
        // クールタイムの起点（design §9.3）。
        await m.addColumn(accounts, accounts.lastPostedAt);
        await m.addColumn(accounts, accounts.cooldownUntil);
        await m.createTable(noteNotifications);
        await m.create(noteNotificationsAndroid);
        if (from >= 3) {
          // settings が既にある（v3 以降）。新しい列だけ足す。
          await m.addColumn(appSettings, appSettings.reactionsEnabled);
          await m.addColumn(appSettings, appSettings.reactionDisplayPolicy);
          await m.addColumn(appSettings, appSettings.draftStackEnabled);
        }
      }
      if (from < 6) {
        // 後追いプローブの実行印と、拾ったノートの重複排除（design §9.5 / §9.8）。
        await m.createTable(noteProbeStates);
        await m.createTable(seenNotes);
      }
      if (from < 7) {
        // カスタム絵文字のキャッシュ（リアクションの表示用）。
        await m.createTable(customEmojis);
      }
      if (from < 8) {
        // リアクションの送信キュー（design §8.2 / §9.10）。
        await m.createTable(pendingReactions);
        await m.create(pendingReactionsByAccount);
        await customStatement(pendingReactionsNoteIndex);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
