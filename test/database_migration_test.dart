import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

/// schema 3 のときの accounts と drafts / settings を作る。
///
/// 移行の確認だけが目的なので、当時の DDL をそのまま書く。列名は drift が
/// 生成する snake_case に合わせる。
///
/// [NativeDatabase] の `setup` は sqlite3 の `Database` を受け取る。型を
/// 書くと `sqlite3` への直接依存が増えるので、`dynamic` で受ける。
void _createV3Schema(dynamic db) {
  db.execute('''
CREATE TABLE accounts (
  id TEXT NOT NULL,
  host TEXT NOT NULL,
  user_id TEXT NOT NULL,
  username TEXT NOT NULL,
  display_name TEXT NULL,
  avatar_url TEXT NULL,
  token_ref TEXT NOT NULL,
  added_at INTEGER NOT NULL,
  is_primary INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
)''');
  db.execute('''
CREATE TABLE drafts (
  id TEXT NOT NULL,
  account_id TEXT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
  text TEXT NOT NULL DEFAULT '',
  cw TEXT NULL,
  visibility TEXT NOT NULL DEFAULT 'public',
  local_only INTEGER NOT NULL DEFAULT 0,
  reply_id TEXT NULL,
  renote_id TEXT NULL,
  local_tag TEXT NULL,
  media_json TEXT NOT NULL DEFAULT '[]',
  state TEXT NOT NULL DEFAULT 'local',
  last_error_code TEXT NULL,
  last_error_message TEXT NULL,
  attempt_count INTEGER NOT NULL DEFAULT 0,
  next_attempt_at INTEGER NULL,
  sent_note_id TEXT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  queued_at INTEGER NULL,
  sending_started_at INTEGER NULL,
  sent_at INTEGER NULL,
  PRIMARY KEY (id)
)''');
  db.execute(
    'CREATE INDEX drafts_by_account ON drafts (account_id, updated_at)',
  );
  db.execute('''
CREATE TABLE settings (
  id INTEGER NOT NULL DEFAULT 1,
  default_visibility TEXT NOT NULL DEFAULT 'public',
  PRIMARY KEY (id)
)''');
  db.execute(
    "INSERT INTO accounts (id, host, user_id, username, token_ref, added_at, "
    "is_primary) VALUES ('a1', 'misskey.example', 'u1', 'user1', 'ref-a1', 1, 1)",
  );
  db.execute('PRAGMA user_version = 3');
}

Future<AppDatabase> openMigrated() async {
  final dir = Directory.systemTemp.createTempSync('stow-migration');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/stow.db');
  return AppDatabase.forTesting(
    NativeDatabase(file, setup: (db) => _createV3Schema(db)),
  );
}

Future<void> insertNotification(
  AppDatabase db, {
  required String id,
  required String notificationId,
}) async {
  await db
      .into(db.notifications)
      .insert(
        NotificationsCompanion.insert(
          id: id,
          accountId: 'a1',
          notificationId: notificationId,
          type: 'reaction',
          payloadJson: '{}',
          createdAt: 1,
          fetchedAt: 2,
        ),
        mode: InsertMode.insertOrIgnore,
      );
}

void main() {
  test('schema 3 から最新へ移行してもアカウントが残る', () async {
    final db = await openMigrated();

    final accounts = await (db.select(db.accounts)).get();

    expect(db.schemaVersion, 8);
    expect(accounts, hasLength(1));
    expect(accounts.single.id, 'a1');
    expect(accounts.single.username, 'user1');
    // 既存行のカーソルは null。初回の取得で now が入る（design §2.1）。
    expect(accounts.single.lastNotificationFetchedAt, null);
    // v5 で足したクールタイムの起点も null のまま。
    expect(accounts.single.lastPostedAt, null);
    expect(accounts.single.cooldownUntil, null);
    expect(await (db.select(db.noteNotifications)).get(), isEmpty);
    // v7 で足したカスタム絵文字のキャッシュ。移行後も読み書きできる。
    await db
        .into(db.customEmojis)
        .insert(
          CustomEmojisCompanion.insert(
            host: 'example.test',
            name: 'blobcat',
            url: 'https://example.test/blobcat.png',
            cachedAt: 1,
          ),
        );
    expect(await (db.select(db.customEmojis)).get(), hasLength(1));
    // v6 で足したプローブの表も空で作られる。
    expect(await (db.select(db.noteProbeStates)).get(), isEmpty);
    expect(await (db.select(db.seenNotes)).get(), isEmpty);
    // v8 で足したリアクションのキューも空で作られる。
    expect(await (db.select(db.pendingReactions)).get(), isEmpty);
    await db.close();
  });

  test('移行後に notifications と relations を読み書きできる', () async {
    final db = await openMigrated();

    await insertNotification(db, id: 'a1:n1', notificationId: 'n1');
    await db
        .into(db.relations)
        .insert(
          RelationsCompanion.insert(
            accountId: 'a1',
            userId: 'u2',
            isFollowing: const Value(true),
            cachedAt: 10,
          ),
        );

    expect(await (db.select(db.notifications)).get(), hasLength(1));
    expect(await (db.select(db.relations)).get(), hasLength(1));
    await db.close();
  });

  test('移行後に note_probe_state と seen_notes を読み書きできる', () async {
    final db = await openMigrated();

    await db
        .into(db.noteProbeStates)
        .insert(
          NoteProbeStatesCompanion.insert(
            accountId: 'a1',
            myNoteId: 'note-1',
            probedAt: 5,
          ),
        );
    await db
        .into(db.seenNotes)
        .insert(
          SeenNotesCompanion.insert(
            accountId: 'a1',
            noteId: 'note-2',
            firstSeenAt: 6,
          ),
        );

    expect((await (db.select(db.noteProbeStates)).getSingle()).probedAt, 5);
    expect((await (db.select(db.seenNotes)).getSingle()).noteId, 'note-2');

    // アカウントを消すと一緒に消える。
    await (db.delete(db.accounts)..where((t) => t.id.equals('a1'))).go();
    expect(await (db.select(db.noteProbeStates)).get(), isEmpty);
    expect(await (db.select(db.seenNotes)).get(), isEmpty);
    await db.close();
  });

  test('移行後も (accountId, notificationId) の一意制約が効く', () async {
    final db = await openMigrated();

    await insertNotification(db, id: 'a1:n1', notificationId: 'n1');
    await insertNotification(db, id: 'a1:n1-dup', notificationId: 'n1');

    expect(await (db.select(db.notifications)).get(), hasLength(1));

    await expectLater(
      db
          .into(db.notifications)
          .insert(
            NotificationsCompanion.insert(
              id: 'a1:n1-other',
              accountId: 'a1',
              notificationId: 'n1',
              type: 'reply',
              payloadJson: '{}',
              createdAt: 1,
              fetchedAt: 2,
            ),
          ),
      throwsA(anything),
    );
    await db.close();
  });

  test('アカウントを消すと通知と関係も消える（cascade）', () async {
    final db = await openMigrated();
    await insertNotification(db, id: 'a1:n1', notificationId: 'n1');
    await db
        .into(db.relations)
        .insert(
          RelationsCompanion.insert(
            accountId: 'a1',
            userId: 'u2',
            cachedAt: 10,
          ),
        );

    await (db.delete(db.accounts)..where((t) => t.id.equals('a1'))).go();

    expect(await (db.select(db.notifications)).get(), isEmpty);
    expect(await (db.select(db.relations)).get(), isEmpty);
    await db.close();
  });

  test('移行後の pending_reactions は部分一意で、cascade で消える', () async {
    final db = await openMigrated();

    await db
        .into(db.pendingReactions)
        .insert(
          PendingReactionsCompanion.insert(
            id: 'r1',
            accountId: 'a1',
            noteId: 'note-1',
            reaction: const Value('👍'),
            operation: const Value('add'),
            state: 'queued',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    expect(await (db.select(db.pendingReactions)).get(), hasLength(1));

    // 取り消していない行は (accountId, noteId) で一意（design §8.2）。
    await expectLater(
      db
          .into(db.pendingReactions)
          .insert(
            PendingReactionsCompanion.insert(
              id: 'r1-dup',
              accountId: 'a1',
              noteId: 'note-1',
              state: 'failed',
              createdAt: 2,
              updatedAt: 2,
            ),
          ),
      throwsA(anything),
    );

    // 取り消した行は対象外なので、同じノートに積み直せる。
    await (db.update(db.pendingReactions)..where((t) => t.id.equals('r1')))
        .write(const PendingReactionsCompanion(state: Value('canceled')));
    await db
        .into(db.pendingReactions)
        .insert(
          PendingReactionsCompanion.insert(
            id: 'r2',
            accountId: 'a1',
            noteId: 'note-1',
            reaction: const Value('❤️'),
            state: 'queued',
            createdAt: 3,
            updatedAt: 3,
          ),
        );
    expect(await (db.select(db.pendingReactions)).get(), hasLength(2));

    await (db.delete(db.accounts)..where((t) => t.id.equals('a1'))).go();
    expect(await (db.select(db.pendingReactions)).get(), isEmpty);
    await db.close();
  });
}
