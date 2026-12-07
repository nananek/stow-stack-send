import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/domain/pending_reaction.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';

import 'support/fakes.dart';

Future<void> _addDraft(
  AppDatabase db, {
  required String id,
  required String text,
  required String state,
  String? errorMessage,
}) => db
    .into(db.drafts)
    .insert(
      DraftsCompanion.insert(
        id: id,
        accountId: 'a1',
        body: Value(text),
        state: Value(state),
        lastErrorMessage: Value(errorMessage),
        createdAt: 1,
        updatedAt: 1,
      ),
    );

void main() {
  testWidgets('各行に状態ラベルと理由が出て、下にバナーが常設される', (tester) async {
    // 375dp 幅（Pixel 相当）で、はみ出さないことも見る。
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final tokens = MemoryTokenStore();
    await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
    final accounts = AccountService(db: db, tokens: tokens);
    final drafts = DraftService(db: db);
    await _addDraft(db, id: 'd1', text: '未送信の下書き', state: 'local');
    await _addDraft(db, id: 'd2', text: '送信待ちの下書き', state: 'queued');
    await _addDraft(db, id: 'd3', text: '送信中の下書き', state: 'sending');
    await _addDraft(db, id: 'd4', text: '送信済みの下書き', state: 'sent');
    await _addDraft(
      db,
      id: 'd5',
      text: '失敗した下書き',
      state: 'failed',
      errorMessage: '本文が長すぎます',
    );

    // ここでは同期を動かさない（動かすと sending は起動時に queued へ戻る）。
    final home = HomeController(accounts, drafts);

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

    expect(find.textContaining('未送信 ・'), findsOneWidget);
    expect(find.textContaining('送信待ち ・'), findsOneWidget);
    expect(find.textContaining('送信中 ・'), findsOneWidget);
    expect(find.textContaining('送信済み ・'), findsOneWidget);
    expect(find.textContaining('失敗 ・'), findsOneWidget);

    // 送信待ちの理由と、失敗の理由（1 行）。
    expect(find.textContaining('Wi-Fi 待ち'), findsOneWidget);
    expect(find.textContaining('本文が長すぎます'), findsOneWidget);

    // 画面下のバナー。リアクションはまだ 0 件。
    // 送信済みは数えない（d4 が sent）。
    expect(find.text('下書き 4 件（送信待ち 1）・リアクション 0 件'), findsOneWidget);
  });

  testWidgets('Wi-Fi が無いときに送信を押すと queued になり「Wi-Fi 待ち」が出る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final tokens = MemoryTokenStore();
    await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
    final accounts = AccountService(db: db, tokens: tokens);
    final drafts = DraftService(db: db);
    await _addDraft(db, id: 'd1', text: 'あとで送る', state: 'local');

    final gate = FakeNetworkGate(wifi: false);
    final api = FakeNoteApi();
    final home = HomeController(
      accounts,
      drafts,
      sync: SyncOrchestrator(
        drafts: drafts,
        accounts: accounts,
        gate: gate,
        tokens: tokens,
        api: api,
      ),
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
    expect(find.text('あとで送る'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('送信'));

    await tester.runAsync(() async {
      for (var i = 0; i < 100; i++) {
        final row = await drafts.find('d1');
        if (row?.state == 'queued') {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('queued にならなかった');
    });
    await tester.pump();

    final row = (await drafts.find('d1'))!;
    expect(row.state, 'queued');
    expect(api.calls, isEmpty, reason: 'Wi-Fi が無いので送らない');
    expect(find.textContaining('Wi-Fi 待ち'), findsOneWidget);
    expect(find.text('下書き 1 件（送信待ち 1）・リアクション 0 件'), findsOneWidget);
  });

  testWidgets('バナーは保留中のリアクションも数える', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final tokens = MemoryTokenStore();
    await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
    final accounts = AccountService(db: db, tokens: tokens);
    final drafts = DraftService(db: db);
    final gate = FakeNetworkGate(wifi: false);
    final sync = SyncOrchestrator(
      drafts: drafts,
      accounts: accounts,
      gate: gate,
      tokens: tokens,
      api: FakeNoteApi(),
    );
    // Wi-Fi が無いので queued のまま。バナーは消えない。
    await sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );
    await sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n2',
      operation: ReactionOperation.add,
      reaction: '🎉',
    );

    final home = HomeController(accounts, drafts, sync: sync);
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

    expect(home.reactionCount, 2);
    expect(find.text('下書き 0 件（送信待ち 0）・リアクション 2 件'), findsOneWidget);
  });
}
