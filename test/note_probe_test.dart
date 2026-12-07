import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/note_probe.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/note_probe_api.dart';

import 'support/fakes.dart';

const int _minute = 60000;
const int _hour = 60 * _minute;
const int _nowMs = 1700000000000;
const String _myNoteId = 'note-1';

class ProbeWorld {
  ProbeWorld({
    required this.db,
    required this.tokens,
    required this.api,
    required this.relations,
    required this.settings,
    required this.service,
  });

  final AppDatabase db;
  final MemoryTokenStore tokens;
  final FakeNoteProbeApi api;
  final RelationCache relations;
  final SettingsService settings;
  final NoteProbeService service;
  int now = _nowMs;

  DateTime get clock => DateTime.fromMillisecondsSinceEpoch(now);

  Future<AccountRow> account() =>
      (db.select(db.accounts)..where((t) => t.id.equals('a1'))).getSingle();
}

Future<ProbeWorld> makeWorld({
  Set<String> mutedUserIds = const <String>{},
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final tokens = MemoryTokenStore();
  final api = FakeNoteProbeApi();
  late ProbeWorld world;
  final relations = RelationCache(
    db: db,
    tokens: tokens,
    api: FakeRelationApi(),
    now: () => DateTime.fromMillisecondsSinceEpoch(world.now),
  );
  final settings = SettingsService(db);
  final service = NoteProbeService(
    db: db,
    tokens: tokens,
    relations: relations,
    settings: settings,
    api: api,
    now: () => DateTime.fromMillisecondsSinceEpoch(world.now),
    mutedUserIds: mutedUserIds,
  );
  world = ProbeWorld(
    db: db,
    tokens: tokens,
    api: api,
    relations: relations,
    settings: settings,
    service: service,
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

Future<void> addReaction(
  AppDatabase db, {
  required String id,
  required String userId,
  required int createdAt,
  String myNoteId = _myNoteId,
  int? notifiedAt,
}) async {
  await db
      .into(db.notifications)
      .insert(
        NotificationsCompanion.insert(
          id: 'a1:$id',
          accountId: 'a1',
          notificationId: id,
          type: 'reaction',
          userId: Value(userId),
          noteId: Value(myNoteId),
          myNoteId: Value(myNoteId),
          reaction: const Value('👍'),
          payloadJson: jsonEncode(
            notificationJson(
              id: id,
              userId: userId,
              noteId: myNoteId,
              createdAt: createdAt,
            ),
          ),
          createdAt: createdAt,
          fetchedAt: createdAt,
          notifiedAt: Value(notifiedAt),
        ),
      );
}

Future<void> seedMutual(AppDatabase db, String userId, {int? cachedAt}) =>
    seedRelation(
      db,
      accountId: 'a1',
      userId: userId,
      isFollowing: true,
      isFollowed: true,
      cachedAt: cachedAt ?? _nowMs,
    );

Future<NoteProbeStateRow?> probeState(AppDatabase db) =>
    (db.select(db.noteProbeStates)..where(
          (t) => t.accountId.equals('a1') & t.myNoteId.equals(_myNoteId),
        ))
        .getSingleOrNull();

void main() {
  test('窓は最初のリアクションから now まで。成功したら probedAt を立てる', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _minute;
    await seedMutual(w.db, 'u1');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);
    w.api.childrenByNote[_myNoteId] = [
      probeNote(
        id: 'c1',
        userId: 'u1',
        createdAt: firstAt + 2 * _minute,
        text: '返信の本文',
        replyId: _myNoteId,
      ),
    ];

    await w.service.run(await w.account());

    final call = w.api.childrenCalls.single;
    expect(call['noteId'], _myNoteId);
    expect(call['sinceDate'], firstAt);
    expect(call['untilDate'], w.now);
    expect(call['limit'], 10);

    final state = await probeState(w.db);
    expect(state?.probedAt, w.now);
    final result = w.service.resultFor('a1', _myNoteId);
    expect(result, isNotNull);
    expect(result!.hits.single.noteId, 'c1');
    expect(result.probedUserIds, {'u1'});
    expect(w.api.userNoteCalls, isEmpty);

    // 成功後は再実行しない（API も叩かない）。
    await w.service.run(await w.account());
    expect(w.api.childrenCalls, hasLength(1));
  });

  test('最初のリアクションから 15 分未満は走らない', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await addReaction(
      w.db,
      id: 'x1',
      userId: 'u1',
      createdAt: w.now - 5 * _minute,
    );

    await w.service.run(await w.account());

    expect(w.api.childrenCalls, isEmpty);
    expect(await probeState(w.db), isNull);
    expect(w.service.resultFor('a1', _myNoteId), isNull);
  });

  test('通知済みでも未プローブなら Wi-Fi 復帰後に走る', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await addReaction(
      w.db,
      id: 'x1',
      userId: 'u1',
      createdAt: w.now - 40 * _minute,
      notifiedAt: w.now - 20 * _minute,
    );

    await w.service.run(await w.account());

    expect(w.api.childrenCalls, hasLength(1));
    expect((await probeState(w.db))?.probedAt, w.now);
  });

  test('窓の終わりは最初のリアクション + 24 時間を超えない', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _hour;
    await seedMutual(w.db, 'u1');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);

    await w.service.run(await w.account());

    final call = w.api.childrenCalls.single;
    expect(call['sinceDate'], firstAt);
    expect(call['untilDate'], firstAt + 24 * _hour);
  });

  test('通信エラーと 5xx では probedAt を立てず、次の回で再試行する', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    await seedMutual(w.db, 'u1');
    await addReaction(
      w.db,
      id: 'x1',
      userId: 'u1',
      createdAt: w.now - 20 * _minute,
    );

    // ネットワーク断（status なし）。
    w.api.childrenFailWith = const NoteProbeException(message: '接続できません');
    await w.service.run(await w.account());
    expect(await probeState(w.db), isNull);
    expect(w.service.isProbePending('a1', _myNoteId), isTrue);

    // 5xx。
    w.api.childrenFailWith = const NoteProbeException(
      statusCode: 503,
      message: '503',
    );
    await w.service.run(await w.account());
    expect(await probeState(w.db), isNull);
    expect(w.service.isProbePending('a1', _myNoteId), isTrue);
    expect(w.api.childrenCalls, hasLength(2));

    // 回復したら 3 回目で成功する。
    w.api.childrenFailWith = null;
    await w.service.run(await w.account());
    expect(w.api.childrenCalls, hasLength(3));
    expect((await probeState(w.db))?.probedAt, w.now);
    expect(w.service.isProbePending('a1', _myNoteId), isFalse);
  });

  test('B を先に 1 回、A は B で見つからなかったリアクターだけ', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _minute;
    await seedMutual(w.db, 'u1');
    await seedMutual(w.db, 'u2');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);
    await addReaction(w.db, id: 'x2', userId: 'u2', createdAt: firstAt);
    w.api.childrenByNote[_myNoteId] = [
      probeNote(
        id: 'c1',
        userId: 'u1',
        createdAt: firstAt + _minute,
        text: '引用の本文',
        renoteId: _myNoteId,
      ),
    ];
    w.api.notesByUser['u2'] = [
      probeNote(
        id: 'n2',
        userId: 'u2',
        createdAt: firstAt + 3 * _minute,
        text: '別ノートの感想',
      ),
    ];

    await w.service.run(await w.account());

    expect(w.api.order, ['children', 'u:u2']);
    expect(w.api.userNoteCalls.single['limit'], 3);
    expect(w.api.userNoteCalls.single['untilDate'], w.now);

    final result = w.service.resultFor('a1', _myNoteId)!;
    expect(result.hits.map((hit) => hit.noteId), containsAll(['c1', 'n2']));
  });

  test('全員が B で見つかれば A は呼ばない', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _minute;
    await seedMutual(w.db, 'u1');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);
    w.api.childrenByNote[_myNoteId] = [
      probeNote(
        id: 'c1',
        userId: 'u1',
        createdAt: firstAt + _minute,
        text: '返信',
        replyId: _myNoteId,
      ),
    ];

    await w.service.run(await w.account());

    expect(w.api.order, ['children']);
    expect(w.api.userNoteCalls, isEmpty);
  });

  test('スコアの高い順に上位 3 件だけ返す', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _minute;
    for (final user in ['u1', 'u2', 'u3', 'u4']) {
      await seedMutual(w.db, user);
      await addReaction(w.db, id: 'x-$user', userId: user, createdAt: firstAt);
    }
    final at = firstAt + _hour;
    w.api.childrenByNote[_myNoteId] = [
      probeNote(
        id: 'quote',
        userId: 'u1',
        createdAt: at,
        text: '引用',
        renoteId: _myNoteId,
      ),
      probeNote(
        id: 'reply',
        userId: 'u2',
        createdAt: at,
        text: '返信',
        replyId: _myNoteId,
      ),
      probeNote(
        id: 'mention',
        userId: 'u3',
        createdAt: at,
        text: 'メンション',
        mentions: const ['u-a1'],
      ),
      probeNote(id: 'plain', userId: 'u4', createdAt: at, text: '無関係'),
    ];

    await w.service.run(await w.account());

    final result = w.service.resultFor('a1', _myNoteId)!;
    expect(result.hits.map((hit) => hit.noteId), ['quote', 'reply', 'mention']);
    // 経過は 1 時間で (24 - 1) * 2 = 46。
    expect(result.hits[0].score, closeTo(100 + 40 + 46, 0.001));
    expect(result.hits[1].score, closeTo(80 + 40 + 46, 0.001));
    expect(result.hits[2].score, closeTo(60 + 46, 0.001));
    expect(result.hitFor('u4'), isNull);
    expect(result.searchedFor('u4'), isTrue);
  });

  test('同点は createdAt の新しい順', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 40 * _hour;
    await seedMutual(w.db, 'u1');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);
    final oldAt = firstAt + 25 * _hour;
    final newAt = firstAt + 26 * _hour;
    w.api.childrenByNote[_myNoteId] = [
      probeNote(id: 'old', userId: 'u1', createdAt: oldAt, text: '古い'),
      probeNote(id: 'new', userId: 'u1', createdAt: newAt, text: '新しい'),
    ];

    await w.service.run(await w.account());

    final result = w.service.resultFor('a1', _myNoteId)!;
    expect(result.hits.first.noteId, 'new');
    expect(result.hits[1].noteId, 'old');
    // 24 時間を超えたぶんは 0（マイナスにしない）。
    expect(result.hits.first.score, 0);
  });

  test('自分・純粋Renote・ミュート・seen_notes は通知に載せない', () async {
    final w = await makeWorld(mutedUserIds: {'u2'});
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _minute;
    await seedMutual(w.db, 'u1');
    await seedMutual(w.db, 'u2');
    await seedMutual(w.db, 'u3');
    // 自分もリアクターとして扱う（自分のノートに自分でリアクションした場合）。
    await seedMutual(w.db, 'u-a1');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);
    await addReaction(w.db, id: 'x2', userId: 'u2', createdAt: firstAt);
    await addReaction(w.db, id: 'x3', userId: 'u3', createdAt: firstAt);
    await addReaction(w.db, id: 'x4', userId: 'u-a1', createdAt: firstAt);

    w.api.childrenByNote[_myNoteId] = [
      // 自分のノート（自分が返信した）。
      probeNote(
        id: 'mine',
        userId: 'u-a1',
        createdAt: firstAt + _minute,
        text: '自分の返信',
        replyId: _myNoteId,
      ),
      // 純粋Renote。
      probeNote(
        id: 'pure',
        userId: 'u1',
        createdAt: firstAt + _minute,
        renoteId: 'other-note',
      ),
    ];
    // ミュート済み u2。
    w.api.notesByUser['u2'] = [
      probeNote(id: 'muted', userId: 'u2', createdAt: firstAt + _minute),
    ];
    // u3 は既に別のプローブで拾っている。
    await w.db
        .into(w.db.seenNotes)
        .insert(
          SeenNotesCompanion.insert(
            accountId: 'a1',
            noteId: 'seen-note',
            firstSeenAt: firstAt,
          ),
        );
    w.api.notesByUser['u3'] = [
      probeNote(id: 'seen-note', userId: 'u3', createdAt: firstAt + _minute),
    ];

    await w.service.run(await w.account());

    final result = w.service.resultFor('a1', _myNoteId)!;
    expect(result.hits, isEmpty);
    // 走査自体は全員に対して行う（A は u2 と u3 だけ）。
    expect(w.api.order, ['children', 'u:u2', 'u:u3']);
    expect((await probeState(w.db))?.probedAt, w.now);
  });

  test('拾ったノートは seen_notes に残し、次のプローブで重複させない', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _minute;
    await seedMutual(w.db, 'u1');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);
    w.api.childrenByNote[_myNoteId] = [
      probeNote(
        id: 'c1',
        userId: 'u1',
        createdAt: firstAt + _minute,
        text: '返信',
        replyId: _myNoteId,
      ),
    ];

    await w.service.run(await w.account());

    final seen = await w.db.select(w.db.seenNotes).get();
    expect(seen.map((row) => row.noteId), ['c1']);
    expect(seen.single.firstSeenAt, w.now);
  });

  test('A が 5xx のときは B が成功していても probedAt を立てない', () async {
    final w = await makeWorld();
    addTearDown(w.db.close);
    final firstAt = w.now - 30 * _minute;
    await seedMutual(w.db, 'u1');
    await addReaction(w.db, id: 'x1', userId: 'u1', createdAt: firstAt);
    w.api.userFailures['u1'] = const NoteProbeException(
      statusCode: 500,
      message: '500',
    );

    await w.service.run(await w.account());

    expect(await probeState(w.db), isNull);
    expect(w.service.resultFor('a1', _myNoteId), isNull);
  });

  group('scoreProbeNote', () {
    const url = 'https://misskey.example/notes/note-1';
    ProbeNote note({
      String? replyId,
      String? renoteId,
      String? threadId,
      String? text,
      List<String> mentions = const [],
      int createdAt = 0,
    }) => probeNote(
      id: 'n',
      userId: 'u1',
      createdAt: createdAt,
      replyId: replyId,
      renoteId: renoteId,
      threadId: threadId,
      text: text,
      mentions: mentions,
    );

    test('引用 +100・返信 +80 は B のときだけ', () {
      expect(
        scoreProbeNote(
          note: note(renoteId: _myNoteId),
          source: ProbeNoteSource.children,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        closeTo(100 + 40 + 48, 0.001),
      );
      expect(
        scoreProbeNote(
          note: note(replyId: _myNoteId),
          source: ProbeNoteSource.children,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        closeTo(80 + 40 + 48, 0.001),
      );
      // A の返信には +80 を付けない（同じスレッドの +40 だけ）。
      expect(
        scoreProbeNote(
          note: note(replyId: _myNoteId),
          source: ProbeNoteSource.userNotes,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        closeTo(40 + 48, 0.001),
      );
    });

    test('メンションと自分のノート URL は +60', () {
      expect(
        scoreProbeNote(
          note: note(mentions: const ['u-a1']),
          source: ProbeNoteSource.userNotes,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        closeTo(60 + 48, 0.001),
      );
      expect(
        scoreProbeNote(
          note: note(text: 'これは $url の話'),
          source: ProbeNoteSource.userNotes,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        closeTo(60 + 48, 0.001),
      );
    });

    test('同じスレッドは threadId でも +40', () {
      expect(
        scoreProbeNote(
          note: note(threadId: _myNoteId),
          source: ProbeNoteSource.userNotes,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        closeTo(40 + 48, 0.001),
      );
    });

    test('経過は max(0, 24 - 時間) * 2', () {
      expect(
        scoreProbeNote(
          note: note(createdAt: 12 * _hour),
          source: ProbeNoteSource.userNotes,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        closeTo(24, 0.001),
      );
      expect(
        scoreProbeNote(
          note: note(createdAt: 30 * _hour),
          source: ProbeNoteSource.userNotes,
          myNoteId: _myNoteId,
          myUserId: 'u-a1',
          myNoteUrl: url,
          since: 0,
        ),
        0,
      );
    });
  });
}
