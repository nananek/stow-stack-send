import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/notifications_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';

import 'support/fakes.dart';

/// 画面のテスト中に流れる非同期（Drift・関係キャッシュ）を片付ける。
///
/// 読み込み中は `CircularProgressIndicator` が回り続けるので、`pumpAndSettle`
/// は使わない。実時間を進めてから、遷移アニメーションぶんを 1 回で流す。
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

AppDatabase _memoryDb() {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

void main() {
  final base = DateTime(2026, 12, 7, 12).millisecondsSinceEpoch;
  DateTime now() => DateTime.fromMillisecondsSinceEpoch(base);

  testWidgets('ノートごとにまとめて本文・内訳・相対時刻を出す', (tester) async {
    final db = _memoryDb();
    await seedAccount(db, id: 'a1');
    // ノート A: リアクション 2 + 返信 1。本文はリアクションの payload から。
    await seedNotificationRow(
      db,
      id: 'n1',
      type: 'reaction',
      myNoteId: 'note-a',
      userId: 'u1',
      username: 'alice',
      text: 'ノートAの本文',
      reaction: '❤',
      createdAt: base - 90 * 60 * 1000,
    );
    await seedNotificationRow(
      db,
      id: 'n2',
      type: 'reaction',
      myNoteId: 'note-a',
      userId: 'u2',
      username: 'bob',
      text: 'ノートAの本文',
      reaction: '🎉',
      createdAt: base - 12 * 60 * 1000,
    );
    await seedNotificationRow(
      db,
      id: 'n3',
      type: 'reply',
      myNoteId: 'note-a',
      userId: 'u3',
      username: 'carol',
      text: 'いいですね',
      createdAt: base - 30 * 60 * 1000,
    );
    // ノート B: リアクション 1 + 引用 1。
    await seedNotificationRow(
      db,
      id: 'n4',
      type: 'reaction',
      myNoteId: 'note-b',
      userId: 'u4',
      username: 'dave',
      text: 'ノートBの本文',
      reaction: '👍',
      createdAt: base - 3 * 60 * 60 * 1000,
    );
    await seedNotificationRow(
      db,
      id: 'n5',
      type: 'quote',
      myNoteId: 'note-b',
      userId: 'u5',
      username: 'erin',
      text: '引用しました',
      createdAt: base - 2 * 60 * 60 * 1000,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: NotificationsScreen(
          deps: NotificationScreenDeps(db: db, now: now),
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('ノートAの本文'), findsOneWidget);
    expect(find.text('ノートBの本文'), findsOneWidget);
    expect(find.textContaining('❤ 2・↩ 1'), findsOneWidget);
    expect(find.textContaining('❤ 1・❝ 1'), findsOneWidget);
    // 最新はノート A の 12 分前。ノート B は 2 時間前。
    expect(find.textContaining('12 分前'), findsOneWidget);
    expect(find.textContaining('2 時間前'), findsOneWidget);
  });

  testWidgets('通知が無ければ「通知はまだありません」', (tester) async {
    final db = _memoryDb();
    await seedAccount(db, id: 'a1');

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: NotificationsScreen(
          deps: NotificationScreenDeps(db: db, now: now),
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('通知はまだありません'), findsOneWidget);
  });

  testWidgets('行をタップすると詳細が開き、リアクション・返信・非表示件数を出す', (tester) async {
    final db = _memoryDb();
    final tokens = MemoryTokenStore();
    await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
    await seedNotificationRow(
      db,
      id: 'n1',
      type: 'reaction',
      myNoteId: 'note-a',
      userId: 'u1',
      username: 'alice',
      host: 'example.social',
      text: 'ノートAの本文',
      cw: 'ネタバレ',
      reaction: '👍',
      createdAt: base - 5 * 60 * 1000,
    );
    // mutual ではないので表示ポリシーで伏せる。
    await seedNotificationRow(
      db,
      id: 'n2',
      type: 'reaction',
      myNoteId: 'note-a',
      userId: 'u2',
      username: 'bob',
      text: 'ノートAの本文',
      reaction: '😀',
      createdAt: base - 4 * 60 * 1000,
    );
    await seedNotificationRow(
      db,
      id: 'n3',
      type: 'reply',
      myNoteId: 'note-a',
      userId: 'u3',
      username: 'carol',
      text: 'すごくいい話でした',
      createdAt: base - 3 * 60 * 1000,
    );
    await seedRelation(
      db,
      accountId: 'a1',
      userId: 'u1',
      isFollowing: true,
      isFollowed: true,
      cachedAt: 1,
    );
    await seedRelation(db, accountId: 'a1', userId: 'u2', cachedAt: 1);
    final relations = RelationCache(
      db: db,
      tokens: tokens,
      api: FakeRelationApi(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: NotificationsScreen(
          deps: NotificationScreenDeps(db: db, relations: relations, now: now),
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.text('ノートAの本文'));
    await _settle(tester);

    expect(find.text('反応'), findsOneWidget);
    // 自分のノート。CW と本文は payload から。
    expect(find.text('CW: ネタバレ'), findsOneWidget);
    expect(find.text('ノートAの本文'), findsOneWidget);
    // 返信は表示ポリシーの対象外なのでそのまま出る。
    expect(find.text('「すごくいい話でした」'), findsOneWidget);
    // リアクションは相互フォローの u1 だけ。
    expect(find.text('@alice@example.social'), findsOneWidget);
    expect(find.textContaining('👍'), findsOneWidget);
    expect(find.textContaining('相互フォロー'), findsOneWidget);
    expect(find.text('@bob'), findsNothing);
    expect(find.text('ほか 1 件は非表示'), findsOneWidget);
  });

  testWidgets('ベルのバッジは未提示の件数だけで、タップで一覧が開く', (tester) async {
    final db = _memoryDb();
    await seedAccount(db, id: 'a1');
    await seedNotificationRow(
      db,
      id: 'n1',
      type: 'reaction',
      myNoteId: 'note-a',
      text: '通知されたノート',
      createdAt: base - 60 * 1000,
      notifiedAt: base - 30 * 1000,
    );
    await seedNotificationRow(
      db,
      id: 'n2',
      type: 'reaction',
      myNoteId: 'note-b',
      text: '未提示のノート',
      createdAt: base - 2 * 60 * 1000,
    );
    await seedNotificationRow(
      db,
      id: 'n3',
      type: 'reply',
      myNoteId: 'note-b',
      text: '未提示の返信',
      createdAt: base - 3 * 60 * 1000,
    );

    final home = HomeController(
      AccountService(db: db, tokens: MemoryTokenStore()),
      DraftService(db: db),
    );

    await tester.pumpWidget(
      StowStackSendApp(
        home: home,
        miAuth: MiAuthClient(dio: defaultDio()),
        notificationDeps: NotificationScreenDeps(db: db, now: now),
      ),
    );
    await tester.runAsync(() async {
      while (home.loading) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pump();

    // notifiedAt が null の 2 件だけを数える。
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byTooltip('通知'));
    await _settle(tester);

    expect(find.text('通知'), findsOneWidget);
    expect(find.text('未提示のノート'), findsOneWidget);
    expect(find.text('通知されたノート'), findsOneWidget);
  });

  testWidgets('提示済みだけならベルのバッジは出ない', (tester) async {
    final db = _memoryDb();
    await seedAccount(db, id: 'a1');
    await seedNotificationRow(
      db,
      id: 'n1',
      type: 'reaction',
      myNoteId: 'note-a',
      text: 'ノート',
      createdAt: base - 60 * 1000,
      notifiedAt: base - 30 * 1000,
    );
    final home = HomeController(
      AccountService(db: db, tokens: MemoryTokenStore()),
      DraftService(db: db),
    );

    await tester.pumpWidget(
      StowStackSendApp(
        home: home,
        miAuth: MiAuthClient(dio: defaultDio()),
      ),
    );
    await tester.runAsync(() async {
      while (home.loading) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pump();

    expect(home.unreadNotificationCount, 0);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('OS 通知の payload から詳細を開き、無ければ一覧を開く', (tester) async {
    final db = _memoryDb();
    await seedAccount(db, id: 'a1');
    await seedNotificationRow(
      db,
      id: 'n1',
      type: 'reaction',
      myNoteId: 'note-a',
      text: 'タップで開くノート',
      createdAt: base - 60 * 1000,
    );
    final deps = NotificationScreenDeps(db: db, now: now);
    final navigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        navigatorKey: navigatorKey,
        home: const Scaffold(body: Text('ホーム')),
      ),
    );

    // payload あり: そのノートの詳細。
    await tester.runAsync(() async {
      await openNotificationFromPayload(
        navigatorKey.currentState!,
        deps,
        'note-a',
      );
    });
    await _settle(tester);
    expect(find.text('反応'), findsOneWidget);
    expect(find.text('タップで開くノート'), findsOneWidget);

    // 戻って、見つからない payload は一覧へ。
    navigatorKey.currentState!.pop();
    await _settle(tester);
    await tester.runAsync(() async {
      await openNotificationFromPayload(navigatorKey.currentState!, deps, null);
    });
    await _settle(tester);
    expect(find.text('通知'), findsOneWidget);
    expect(find.text('タップで開くノート'), findsOneWidget);
  });
}
