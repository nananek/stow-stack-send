import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/notification_presenter.dart';
import 'package:stowstacksend/application/note_probe.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/notify/local_notifier.dart';

import 'support/fakes.dart';

const int _nowMs = 1700000000000;
const int _minute = 60000;

class World {
  World({
    required this.db,
    required this.tokens,
    required this.relationApi,
    required this.relations,
    required this.settings,
    required this.notifier,
    required this.presenter,
  });

  final AppDatabase db;
  final MemoryTokenStore tokens;
  final FakeRelationApi relationApi;
  final RelationCache relations;
  final SettingsService settings;
  final RecordingNotifier notifier;
  final NotificationPresenter presenter;
  int now = _nowMs;

  DateTime get clock => DateTime.fromMillisecondsSinceEpoch(now);
}

/// プローブ結果の差し込みだけを確かめるための読み口。
class FakeFollowUps implements NoteFollowUpSource {
  final Map<String, NoteProbeResult> results = {};
  final Set<String> pending = {};

  @override
  NoteProbeResult? resultFor(String accountId, String myNoteId) =>
      results['$accountId:$myNoteId'];

  @override
  bool isProbePending(String accountId, String myNoteId) =>
      pending.contains('$accountId:$myNoteId');
}

Future<World> makeWorld({NoteFollowUpSource? followUps}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final tokens = MemoryTokenStore();
  final relationApi = FakeRelationApi();
  late World world;
  final relations = RelationCache(
    db: db,
    tokens: tokens,
    api: relationApi,
    now: () => DateTime.fromMillisecondsSinceEpoch(world.now),
  );
  final settings = SettingsService(db);
  final notifier = RecordingNotifier();
  final presenter = NotificationPresenter(
    db: db,
    settings: settings,
    relations: relations,
    notifier: notifier,
    followUps: followUps,
    now: () => DateTime.fromMillisecondsSinceEpoch(world.now),
  );
  world = World(
    db: db,
    tokens: tokens,
    relationApi: relationApi,
    relations: relations,
    settings: settings,
    notifier: notifier,
    presenter: presenter,
  );
  await seedAccount(
    db,
    id: 'a1',
    tokenRef: 'ref-a1',
    tokens: tokens,
    lastNotificationFetchedAt: 0,
  );
  return world;
}

/// 通知を 1 行入れる。`myNoteId` はまとめる先。
Future<void> addNotification(
  AppDatabase db, {
  required String id,
  String type = 'reaction',
  String userId = 'u1',
  String username = 'alice',
  String myNoteId = 'note-1',
  String? reaction = '👍',
  String? text,
  String? cw,
  int? createdAt,
  int? notifiedAt,
}) async {
  final at = createdAt ?? _nowMs - 20 * _minute;
  final isReaction = type == 'reaction';
  final payload = notificationJson(
    id: id,
    type: type,
    userId: userId,
    username: username,
    host: 'example.com',
    noteId: isReaction ? myNoteId : 'child-$id',
    replyId: type == 'reply' ? myNoteId : null,
    renoteId: type == 'quote' ? myNoteId : null,
    reaction: isReaction ? reaction : null,
    text: text,
    cw: cw,
    createdAt: at,
  );
  await db
      .into(db.notifications)
      .insert(
        NotificationsCompanion.insert(
          id: 'a1:$id',
          accountId: 'a1',
          notificationId: id,
          type: type,
          userId: Value(userId),
          noteId: Value(isReaction ? myNoteId : 'child-$id'),
          myNoteId: Value(myNoteId),
          reaction: Value(isReaction ? reaction : null),
          payloadJson: jsonEncode(payload),
          createdAt: at,
          fetchedAt: at,
          notifiedAt: Value(notifiedAt),
        ),
      );
}

Future<void> seedMutual(AppDatabase db, String userId) => seedRelation(
  db,
  accountId: 'a1',
  userId: userId,
  isFollowing: true,
  isFollowed: true,
  cachedAt: _nowMs,
);

void main() {
  test('返信とリアクションをノート単位の 1 通にまとめ、通知済みにする', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await addNotification(
      w.db,
      id: 'r1',
      type: 'reply',
      userId: 'u2',
      username: 'bob',
      text: '返信の本文',
      createdAt: w.now - 20 * _minute,
    );
    await addNotification(
      w.db,
      id: 'x1',
      userId: 'u1',
      username: 'alice',
      text: '自分のノート',
      createdAt: w.now - 19 * _minute,
    );

    final result = await w.presenter.present(allowNetwork: false);

    expect(result.shown, 1);
    expect(w.notifier.shown, hasLength(1));
    final notification = w.notifier.shown.single;
    expect(notification.id, NotificationIds.reactionBase);
    expect(notification.channel, LocalNotificationChannel.reactions);
    expect(notification.payload, 'note-1');
    expect(notification.onlyAlertOnce, isFalse);
    expect(notification.body, contains('↩ @bob@example.com'));
    expect(notification.body, contains('返信の本文'));
    expect(notification.body, contains('♥ @alice@example.com 👍'));
    expect(notification.body, contains('相互フォロー'));
    expect(notification.privacy, LocalNotificationPrivacy.normal);

    final rows = await w.db.select(w.db.notifications).get();
    expect(rows, hasLength(2));
    expect(rows.every((row) => row.notifiedAt == w.now), isTrue);

    final note = await w.db.select(w.db.noteNotifications).getSingle();
    expect(note.androidId, NotificationIds.reactionBase);
    expect(note.hiddenReactionCount, 0);
  });

  test('同じノートの追加は同じ ID で更新し、鳴らし直さない', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await seedMutual(w.db, 'u3');
    await addNotification(
      w.db,
      id: 'x1',
      userId: 'u1',
      username: 'alice',
      createdAt: w.now - 20 * _minute,
    );

    await w.presenter.present(allowNetwork: false);
    final firstId = w.notifier.shown.single.id;

    // 2 件目は最初の通知から 1 分後。クールタイムはやり直さない。
    await addNotification(
      w.db,
      id: 'x2',
      userId: 'u3',
      username: 'carol',
      createdAt: w.now - _minute,
    );
    final result = await w.presenter.present(allowNetwork: false);

    expect(result.shown, 0);
    expect(result.updated, 1);
    expect(w.notifier.shown, hasLength(2));
    final updated = w.notifier.shown.last;
    expect(updated.id, firstId);
    expect(updated.onlyAlertOnce, isTrue);
    expect(updated.body, contains('@alice@example.com'));
    expect(updated.body, contains('@carol@example.com'));
    expect(await w.db.select(w.db.noteNotifications).get(), hasLength(1));
  });

  test('全件非表示でも通知を出し、非表示の件数を本文に残す', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    // mutual ではない（フォローされているだけ）。
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'u1',
      isFollowing: false,
      isFollowed: true,
      cachedAt: _nowMs,
    );
    await addNotification(w.db, id: 'x1', userId: 'u1', username: 'alice');

    final result = await w.presenter.present(allowNetwork: false);

    expect(result.shown, 1);
    expect(result.hiddenReactions, 1);
    final notification = w.notifier.shown.single;
    expect(notification.body, 'ほか 1 件のリアクションは非表示');
    expect(notification.body, isNot(contains('alice')));
    final note = await w.db.select(w.db.noteNotifications).getSingle();
    expect(note.hiddenReactionCount, 1);
  });

  test('クールタイム中は出さず、最初の反応からちょうど 15 分で出す', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    final firstAt = w.now - _minute;
    await addNotification(
      w.db,
      id: 'x1',
      userId: 'u1',
      username: 'alice',
      createdAt: firstAt,
    );

    final waiting = await w.presenter.present(allowNetwork: false);
    expect(waiting.shown, 0);
    expect(waiting.waiting, 1);
    expect(w.notifier.shown, isEmpty);
    final rows = await w.db.select(w.db.notifications).get();
    expect(rows.single.notifiedAt, isNull);

    // earliestEventAt + 15 分ちょうど。
    w.now = firstAt + 15 * _minute;
    final shown = await w.presenter.present(allowNetwork: false);
    expect(shown.shown, 1);
    expect(w.notifier.shown, hasLength(1));
  });

  test('表示ポリシーを適用し、非表示は件数だけ残す', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await w.settings.setReactionDisplayPolicy(ReactionDisplayPolicy.following);
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'u1',
      isFollowing: true,
      cachedAt: _nowMs,
    );
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'u2',
      isFollowed: true,
      cachedAt: _nowMs,
    );
    await addNotification(
      w.db,
      id: 'x1',
      userId: 'u1',
      username: 'alice',
      createdAt: w.now - 20 * _minute,
    );
    await addNotification(
      w.db,
      id: 'x2',
      userId: 'u2',
      username: 'bob',
      createdAt: w.now - 19 * _minute,
    );

    await w.presenter.present(allowNetwork: false);

    final body = w.notifier.shown.single.body;
    expect(body, contains('@alice@example.com'));
    expect(body, contains('フォロー中'));
    expect(body, isNot(contains('@bob@example.com')));
    expect(body, contains('ほか 1 件のリアクションは非表示'));
    final note = await w.db.select(w.db.noteNotifications).getSingle();
    expect(note.hiddenReactionCount, 1);
  });

  test('プローブが終わっていないノートは通知を出さずに待つ', () async {
    final followUps = FakeFollowUps()
      ..pending.add('a1:note-1');
    final w = await makeWorld(followUps: followUps);
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await addNotification(
      w.db,
      id: 'x1',
      userId: 'u1',
      username: 'alice',
      createdAt: w.now - 20 * _minute,
    );

    final result = await w.presenter.present(allowNetwork: false);

    expect(result.total, 0);
    expect(result.waiting, 1);
    expect(w.notifier.shown, isEmpty);
    expect(
      (await w.db.select(w.db.notifications).getSingle()).notifiedAt,
      isNull,
    );

    // プローブが終われば同じポーリングで出る。
    followUps.pending.clear();
    final shown = await w.presenter.present(allowNetwork: false);
    expect(shown.shown, 1);
    expect(w.notifier.shown, hasLength(1));
  });

  test('プローブ結果をリアクションの行に差し込む', () async {
    final followUps = FakeFollowUps();
    final w = await makeWorld(followUps: followUps);
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await seedMutual(w.db, 'u2');
    final reactionAt = w.now - 20 * _minute;
    await addNotification(
      w.db,
      id: 'x1',
      userId: 'u1',
      username: 'alice',
      createdAt: reactionAt,
    );
    await addNotification(
      w.db,
      id: 'x2',
      userId: 'u2',
      username: 'dave',
      createdAt: reactionAt + _minute,
    );
    followUps.results['a1:note-1'] = NoteProbeResult(
      myNoteId: 'note-1',
      hits: [
        ProbeNoteHit(
          noteId: 'found-1',
          authorId: 'u1',
          createdAt: reactionAt + 12 * _minute,
          score: 100,
          source: ProbeNoteSource.userNotes,
          text: 'あの話おもしろかった',
        ),
      ],
      probedUserIds: const {'u1', 'u2'},
    );

    await w.presenter.present(allowNetwork: false);

    final body = w.notifier.shown.single.body;
    expect(body, contains('→ "あの話おもしろかった" (12 min later)'));
    expect(body, contains('・追記なし'));
  });

  test('「リアクションと返信」がオフなら何も出さない', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await w.settings.setReactionsEnabled(value: false);
    await addNotification(w.db, id: 'x1', userId: 'u1', username: 'alice');

    final result = await w.presenter.present(allowNetwork: false);

    expect(result.total, 0);
    expect(w.notifier.shown, isEmpty);
    final rows = await w.db.select(w.db.notifications).get();
    expect(rows.single.notifiedAt, isNull);
  });
}
