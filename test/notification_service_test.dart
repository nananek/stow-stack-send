import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/notification_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/notification_api.dart';

import 'support/fakes.dart';

const int _nowMs = 1700000000000;

/// テスト 1 本ぶんの世界。時計を握って、カーソルの前後を固定する。
class World {
  World({
    required this.db,
    required this.tokens,
    required this.accounts,
    required this.api,
    required this.clock,
  });

  final AppDatabase db;
  final MemoryTokenStore tokens;
  final AccountService accounts;
  final FakeNotificationApi api;
  DateTime clock;

  late final NotificationService service;

  Future<AccountRow> account() async => (await accounts.find('a1'))!;
}

Future<World> makeWorld({int? cursor, bool withToken = true}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final tokens = MemoryTokenStore();
  final api = FakeNotificationApi();
  final world = World(
    db: db,
    tokens: tokens,
    accounts: AccountService(db: db, tokens: tokens),
    api: api,
    clock: DateTime.fromMillisecondsSinceEpoch(_nowMs, isUtc: true),
  );
  world.service = NotificationService(
    db: db,
    tokens: tokens,
    api: api,
    now: () => world.clock,
  );
  await seedAccount(
    db,
    id: 'a1',
    tokenRef: 'ref-a1',
    tokens: withToken ? tokens : null,
    lastNotificationFetchedAt: cursor,
  );
  return world;
}

Future<List<NotificationRow>> rowsOf(World world) =>
    world.db.select(world.db.notifications).get();

Future<int?> cursorOf(World world) async =>
    (await world.account()).lastNotificationFetchedAt;

void main() {
  test('カーソルが無ければ now を入れて何も取らない', () async {
    final w = await makeWorld(cursor: null);

    final summary = await w.service.fetch(await w.account());

    expect(w.api.calls, isEmpty);
    expect(summary.inserted, 0);
    expect(summary.cursorAfter, _nowMs);
    expect(await cursorOf(w), _nowMs);
    await w.db.close();
  });

  test('sinceDate はカーソルの 60 秒手前、untilDate は now', () async {
    final cursor = _nowMs - const Duration(minutes: 10).inMilliseconds;
    final w = await makeWorld(cursor: cursor);
    w.api.pages.add([fakeNotification(id: 'n1', noteId: 'note-1')]);

    await w.service.fetch(await w.account());

    final call = w.api.calls.single;
    expect(call['base'], 'https://misskey.example');
    expect(call['token'], 'token');
    expect(call['includeTypes'], ['reaction', 'reply', 'quote']);
    expect(call['limit'], 30);
    expect(call['untilDate'], _nowMs);
    expect(
      call['sinceDate'],
      cursor - const Duration(seconds: 60).inMilliseconds,
    );
    expect(call['untilId'], isNull);
    await w.db.close();
  });

  test('応答が limit 未満なら 1 回で終わり、カーソルが untilDate に進む', () async {
    final cursor = _nowMs - const Duration(minutes: 5).inMilliseconds;
    final w = await makeWorld(cursor: cursor);
    w.api.pages.add([
      fakeNotification(id: 'n1', noteId: 'note-1', createdAt: _nowMs - 2000),
      fakeNotification(id: 'n2', noteId: 'note-1', createdAt: _nowMs - 1000),
    ]);

    final summary = await w.service.fetch(await w.account());

    expect(w.api.calls, hasLength(1));
    expect(summary.pages, 1);
    expect(summary.received, 2);
    expect(summary.inserted, 2);
    expect(summary.cursorAfter, _nowMs);
    expect(await cursorOf(w), _nowMs);
    await w.db.close();
  });

  test('limit 件なら最古の ID を untilId にして繰り返し、空で終わる', () async {
    final cursor = _nowMs - const Duration(minutes: 5).inMilliseconds;
    final w = await makeWorld(cursor: cursor);
    w.api.pages.add([
      for (var i = 0; i < 30; i++)
        fakeNotification(
          id: 'n-${1000 + i}',
          noteId: 'note-1',
          createdAt: 1000 + i,
        ),
    ]);
    w.api.pages.add([
      for (var i = 0; i < 5; i++)
        fakeNotification(
          id: 'n-${500 + i}',
          noteId: 'note-1',
          createdAt: 500 + i,
        ),
    ]);
    // 3 回目は呼ばれない（5 件 < limit で終わり）。呼ばれたら空を返す。
    w.api.pages.add(const []);

    final summary = await w.service.fetch(await w.account());

    expect(w.api.calls, hasLength(2));
    expect(w.api.calls[0]['untilId'], isNull);
    expect(w.api.calls[1]['untilId'], 'n-1000');
    expect(summary.pages, 2);
    expect(summary.received, 35);
    expect(summary.inserted, 35);
    expect(summary.cursorAfter, _nowMs);
    expect(await rowsOf(w), hasLength(35));
    await w.db.close();
  });

  test('ページ内は createdAt の昇順で処理し、untilId には最古を渡す', () async {
    final w = await makeWorld(cursor: _nowMs - 1000);
    w.api.pages.add([
      for (var i = 0; i < 30; i++)
        // わざと逆順に並べる。
        fakeNotification(
          id: 'n-${1000 + (29 - i)}',
          noteId: 'note-1',
          createdAt: 1000 + (29 - i),
        ),
    ]);
    w.api.pages.add(const []);

    await w.service.fetch(await w.account());

    expect(w.api.calls[1]['untilId'], 'n-1000');
    await w.db.close();
  });

  test('同じ通知を 2 回取っても増えない（UNIQUE で重複排除）', () async {
    final w = await makeWorld(cursor: _nowMs - 1000);
    final page = [
      fakeNotification(id: 'n1', noteId: 'note-1', createdAt: 1000),
      fakeNotification(
        id: 'n2',
        noteId: 'note-1',
        userId: 'u2',
        createdAt: 2000,
      ),
      fakeNotification(
        id: 'n3',
        type: 'reply',
        noteId: 'child-1',
        replyId: 'note-1',
        userId: 'u3',
        createdAt: 3000,
      ),
    ];
    w.api.pages.add(page);
    w.api.pages.add(List.of(page));

    final first = await w.service.fetch(await w.account());
    final second = await w.service.fetch(await w.account());

    expect(first.inserted, 3);
    expect(second.received, 3);
    expect(second.inserted, 0);
    expect(await rowsOf(w), hasLength(3));
    await w.db.close();
  });

  test('reply/quote は replyId/renoteId から myNoteId を取れないものを捨てる', () async {
    final w = await makeWorld(cursor: _nowMs - 1000);
    w.api.pages.add([
      fakeNotification(id: 'r1', noteId: 'note-r', userId: 'u1'),
      fakeNotification(
        id: 'r2',
        type: 'reply',
        noteId: 'child-1',
        replyId: 'my-1',
        userId: 'u2',
        createdAt: 2000,
      ),
      fakeNotification(
        id: 'q1',
        type: 'quote',
        noteId: 'child-2',
        renoteId: 'my-2',
        userId: 'u3',
        createdAt: 3000,
      ),
      // 返信なのに replyId が無い。まとめる先が分からないので捨てる。
      fakeNotification(
        id: 'r3',
        type: 'reply',
        noteId: 'child-3',
        userId: 'u4',
        createdAt: 4000,
      ),
      // リアクションなのにノートが無い（削除済みなど）。
      fakeNotification(id: 'r4', userId: 'u5', createdAt: 5000),
      // 取得対象外の型。念のためクライアント側でも落とす。
      fakeNotification(
        id: 'm1',
        type: 'mention',
        noteId: 'child-4',
        userId: 'u6',
        createdAt: 6000,
      ),
    ]);

    final summary = await w.service.fetch(await w.account());

    expect(summary.received, 6);
    expect(summary.inserted, 3);
    expect(summary.discarded, 3);

    final rows = await rowsOf(w);
    final byNotificationId = {for (final row in rows) row.notificationId: row};
    expect(byNotificationId.keys.toSet(), {'r1', 'r2', 'q1'});
    expect(byNotificationId['r1']!.myNoteId, 'note-r');
    expect(byNotificationId['r2']!.myNoteId, 'my-1');
    expect(byNotificationId['r2']!.noteId, 'child-1');
    expect(byNotificationId['q1']!.myNoteId, 'my-2');
    expect(byNotificationId['q1']!.type, 'quote');
    await w.db.close();
  });

  test('途中で失敗したらカーソルを進めず、次の取得で取り直す', () async {
    final cursor = _nowMs - const Duration(minutes: 5).inMilliseconds;
    final w = await makeWorld(cursor: cursor);
    w.api.pages.add([
      for (var i = 0; i < 30; i++)
        fakeNotification(
          id: 'n-${1000 + i}',
          noteId: 'note-1',
          createdAt: 1000 + i,
        ),
    ]);
    w.api.failOnCall = 2;

    await expectLater(
      w.service.fetch(await w.account()),
      throwsA(isA<NotificationFetchException>()),
    );

    // 1 ページ目は保存済み。カーソルは動かさない。
    expect(await rowsOf(w), hasLength(30));
    expect(await cursorOf(w), cursor);

    // 復帰後は同じ範囲をもう一度引き、重複は一意制約が落とす。
    w.api.failOnCall = null;
    w.api.pages.add(const []);
    final summary = await w.service.fetch(await w.account());

    expect(summary.sinceDate, cursor - 60000);
    expect(summary.inserted, 0);
    expect(await rowsOf(w), hasLength(30));
    expect(await cursorOf(w), _nowMs);
    await w.db.close();
  });

  test('トークンが無ければ通信せず、カーソルも動かさない', () async {
    final cursor = _nowMs - 1000;
    final w = await makeWorld(cursor: cursor, withToken: false);

    final summary = await w.service.fetch(await w.account());

    expect(w.api.calls, isEmpty);
    expect(summary.tokenMissing, isTrue);
    expect(summary.inserted, 0);
    expect(await cursorOf(w), cursor);
    await w.db.close();
  });
}
