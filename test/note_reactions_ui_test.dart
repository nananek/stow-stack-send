import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/emoji_cache.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/reaction_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/domain/pending_reaction.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/compose_screen.dart';
import 'package:stowstacksend/presentation/note_reactions_screen.dart';
import 'package:stowstacksend/presentation/notifications_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';

import 'support/fakes.dart';

/// 読み込み中は spinner が回るので `pumpAndSettle` を使わない。
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

AppDatabase _memoryDb() {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

/// 1 本ぶんの世界。Wi-Fi は既定で無し（queued のまま）。
class World {
  World({
    required this.db,
    required this.tokens,
    required this.accounts,
    required this.drafts,
    required this.reactions,
    required this.sync,
    required this.account,
  });

  final AppDatabase db;
  final MemoryTokenStore tokens;
  final AccountService accounts;
  final DraftService drafts;
  final ReactionService reactions;
  final SyncOrchestrator sync;
  final AccountRow account;

  NotificationScreenDeps deps({
    HomeController? home,
    EmojiCache? emojis,
    SettingsService? settings,
  }) => NotificationScreenDeps(
    db: db,
    sync: sync,
    home: home,
    emojis: emojis,
    settings: settings,
  );
}

Future<World> makeWorld({bool wifi = false}) async {
  final db = _memoryDb();
  final tokens = MemoryTokenStore();
  final accounts = AccountService(db: db, tokens: tokens);
  await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
  final drafts = DraftService(db: db);
  final reactions = ReactionService(db: db);
  final sync = SyncOrchestrator(
    drafts: drafts,
    accounts: accounts,
    gate: FakeNetworkGate(wifi: wifi),
    tokens: tokens,
    api: FakeNoteApi(),
    reactions: reactions,
    reactionApi: FakeReactionApi(),
  );
  return World(
    db: db,
    tokens: tokens,
    accounts: accounts,
    drafts: drafts,
    reactions: reactions,
    sync: sync,
    account: (await accounts.accounts()).single,
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  World world, {
  HomeController? home,
  EmojiCache? emojis,
  SettingsService? settings,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: NoteReactionsScreen(
        deps: world.deps(home: home, emojis: emojis, settings: settings),
        account: world.account,
        myNoteId: 'note-a',
      ),
    ),
  );
  await _settle(tester);
}

Future<PendingReactionRow> _waitFor(
  WidgetTester tester,
  World world,
  bool Function(PendingReactionRow? row) predicate,
) async {
  late PendingReactionRow row;
  await tester.runAsync(() async {
    for (var i = 0; i < 200; i++) {
      final current = await world.reactions.activeFor('a1', 'note-a');
      if (predicate(current)) {
        row = current!;
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('リアクションの行が期待どおりにならなかった');
  });
  return row;
}

Future<void> _openPicker(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('note-reaction-button')));
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String reaction) async {
  await tester.tap(find.byKey(ValueKey<String>('reaction-option-$reaction')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ピッカーで add → replace → remove が積まれる', (tester) async {
    final world = await makeWorld();
    await _pumpScreen(tester, world);

    await _openPicker(tester);
    await _pick(tester, '👍');
    var row = await _waitFor(
      tester,
      world,
      (r) => r != null && r.operation == ReactionOperation.add.wire,
    );
    expect(row.reaction, '👍');
    await _settle(tester);
    expect(find.text('Wi-Fi 待ち'), findsOneWidget);

    await _openPicker(tester);
    await _pick(tester, '🎉');
    row = await _waitFor(
      tester,
      world,
      (r) => r != null && r.operation == ReactionOperation.replace.wire,
    );
    expect(row.reaction, '🎉');

    // 同じものをもう一度選ぶと解除。
    await _settle(tester);
    await _openPicker(tester);
    await _pick(tester, '🎉');
    row = await _waitFor(
      tester,
      world,
      (r) => r != null && r.operation == ReactionOperation.remove.wire,
    );
    expect(row.reaction, isNull);
    expect(row.state, PendingReactionState.queued.wire);
    await _settle(tester);
    expect(find.text('解除待ち（Wi-Fi 待ち）'), findsOneWidget);
  });

  testWidgets('失敗した保留を表示し、再試行で送信待ちに戻る', (tester) async {
    final world = await makeWorld();
    final queued = await world.reactions.enqueue(
      accountId: 'a1',
      noteId: 'note-a',
      operation: ReactionOperation.add,
      reaction: '👍',
    );
    await (world.db.update(
      world.db.pendingReactions,
    )..where((t) => t.id.equals(queued.id))).write(
      const PendingReactionsCompanion(
        state: Value('failed'),
        lastErrorMessage: Value('たいちょうふりょう'),
      ),
    );

    await _pumpScreen(tester, world);
    expect(find.text('失敗'), findsOneWidget);
    expect(find.byKey(const Key('reaction-retry')), findsOneWidget);
    expect(find.byKey(const Key('reaction-cancel')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reaction-retry')));
    await _waitFor(
      tester,
      world,
      (r) => r != null && r.state == PendingReactionState.queued.wire,
    );
    await _settle(tester);
    expect(find.text('Wi-Fi 待ち'), findsOneWidget);
    expect(find.byKey(const Key('reaction-retry')), findsNothing);
  });

  testWidgets('失敗した保留を取り消すと表示から消える', (tester) async {
    final world = await makeWorld();
    final queued = await world.reactions.enqueue(
      accountId: 'a1',
      noteId: 'note-a',
      operation: ReactionOperation.add,
      reaction: '👍',
    );
    await (world.db.update(world.db.pendingReactions)
          ..where((t) => t.id.equals(queued.id)))
        .write(const PendingReactionsCompanion(state: Value('failed')));

    await _pumpScreen(tester, world);
    await tester.tap(find.byKey(const Key('reaction-cancel')));
    await tester.runAsync(() async {
      for (var i = 0; i < 200; i++) {
        final row = await world.reactions.find(queued.id);
        if (row?.state == PendingReactionState.canceled.wire) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('取り消しにならなかった');
    });
    await _settle(tester);
    expect(find.byKey(const Key('reaction-retry')), findsNothing);
    expect(find.text('失敗'), findsNothing);
  });

  testWidgets('返信ボタンで下書きを作り、編集画面を開く', (tester) async {
    final world = await makeWorld();
    final home = HomeController(world.accounts, world.drafts);
    await tester.runAsync(home.load);

    await _pumpScreen(tester, world, home: home);
    await tester.tap(find.byKey(const Key('note-reply-button')));
    await tester.runAsync(() async {
      for (var i = 0; i < 200; i++) {
        if ((await world.drafts.listFor('a1')).isNotEmpty) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('返信の下書きができなかった');
    });
    await tester.pumpAndSettle();

    final drafts = await world.drafts.listFor('a1');
    expect(drafts, hasLength(1));
    expect(drafts.single.replyId, 'note-a');
    expect(find.byType(ComposeScreen), findsOneWidget);
  });

  testWidgets('リアクション一覧にアイコンと、グレーの表示名が出る', (tester) async {
    final world = await makeWorld();
    await world.db
        .into(world.db.notifications)
        .insert(
          NotificationsCompanion.insert(
            id: 'n-actor',
            accountId: 'a1',
            notificationId: 'srv-actor',
            type: 'reaction',
            userId: const Value('u-actor'),
            noteId: const Value('note-a'),
            myNoteId: const Value('note-a'),
            reaction: const Value('👍'),
            payloadJson:
                '{"note":{"id":"note-a","text":"テスト"},'
                '"user":{"id":"u-actor","username":"kaze","name":"かぜ",'
                '"avatarUrl":"https://example.invalid/kaze.png"}}',
            createdAt: 1,
            fetchedAt: 1,
          ),
        );
    final settings = SettingsService(world.db);
    await settings.setReactionDisplayPolicy(ReactionDisplayPolicy.all);

    await _pumpScreen(tester, world, settings: settings);

    expect(find.text('@kaze'), findsOneWidget);
    expect(find.text('かぜ'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            (w.image as NetworkImage).url == 'https://example.invalid/kaze.png',
      ),
      findsOneWidget,
    );
  });

  testWidgets('カスタム絵文字を並べ、名前で絞れる', (tester) async {
    final world = await makeWorld();
    final now = DateTime(2026, 12, 7, 12);
    await world.db
        .into(world.db.customEmojis)
        .insert(
          CustomEmojisCompanion.insert(
            host: world.account.host,
            name: 'blobcat',
            url: 'https://example.invalid/blobcat.png',
            cachedAt: now.millisecondsSinceEpoch,
          ),
        );
    final emojis = EmojiCache(db: world.db, now: () => now);

    await _pumpScreen(tester, world, emojis: emojis);
    await _openPicker(tester);

    expect(
      find.byKey(const ValueKey<String>('reaction-option-:blobcat:')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('reaction-option-👍')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'blob');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('reaction-option-:blobcat:')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('reaction-option-👍')),
      findsNothing,
    );

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('該当する絵文字がありません'), findsOneWidget);
  });
}
