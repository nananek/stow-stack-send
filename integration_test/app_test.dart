// 端末（エミュレータ）で実アプリを動かす確認。
//
//   python3 tool/stub_misskey.py --port 8000 &
//   flutter test integration_test/app_test.dart -d emulator-5558
//
// M0（MiAuth・アカウント一覧）と M1（下書きの作成・永続化）を通す。
// スタブは check のたびに別のユーザーを返すので、期待する名前は
// 追加後の controller から取る（固定の名前を書かない）。

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/network/wifi_network_gate.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

const _stubHost = '10.0.2.2:8000';
const _stubInput = 'http://$_stubHost';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MiAuth で 2 アカウントを追加して一覧に並ぶ', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final tokens = SecureTokenStore();
    final home = HomeController(
      AccountService(db: db, tokens: tokens),
      DraftService(db: db),
    );

    await tester.pumpWidget(
      StowStackSendApp(
        home: home,
        miAuth: MiAuthClient(),
        // 承認ページは開かない。ブラウザが前面に出ると pump が止まるため。
        authorizationLauncher: (_) async {},
      ),
    );
    await _pumpUntil(tester, () => !home.loading);
    expect(find.text('アカウントがありません'), findsOneWidget);

    // 1 人目: ホーム → アカウント一覧 → 追加
    await _openAccounts(tester);
    expect(find.text('アカウントがありません'), findsOneWidget);

    await _addAccount(tester, _stubInput);
    await _pumpUntil(
      tester,
      () async => (await db.select(db.accounts).get()).isNotEmpty,
      timeout: const Duration(seconds: 60),
    );
    final first = (await db.select(db.accounts).get()).single;
    expect(first.host, _stubHost);
    expect(first.isPrimary, isTrue);
    expect(await tokens.read(first.tokenRef), startsWith('stub-token-'));
    await _pumpUntil(
      tester,
      () => find.text('@${first.username}@$_stubHost').evaluate().isNotEmpty,
    );

    // 2 人目: 一覧の FAB から追加
    await _addAccount(tester, _stubInput);
    await _pumpUntil(
      tester,
      () async => (await db.select(db.accounts).get()).length == 2,
      timeout: const Duration(seconds: 60),
    );
    await tester.pump();
    final rows = await db.select(db.accounts).get();
    expect(rows.where((r) => r.isPrimary), hasLength(1));
    for (final row in rows) {
      await _pumpUntil(
        tester,
        () => find.text('@${row.username}@$_stubHost').evaluate().isNotEmpty,
      );
      expect(find.text('@${row.username}@$_stubHost'), findsWidgets);
    }

    for (final row in rows) {
      await tokens.delete(row.tokenRef);
    }
    await db.close();
  });

  testWidgets('下書きを書いて一覧に出る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final accounts = AccountService(db: db, tokens: SecureTokenStore());
    final drafts = DraftService(db: db);
    await _seedAccount(db, 'a1');
    final home = HomeController(accounts, drafts);

    await tester.pumpWidget(
      StowStackSendApp(
        home: home,
        miAuth: MiAuthClient(),
        authorizationLauncher: (_) async {},
      ),
    );
    await _pumpUntil(tester, () => !home.loading);
    expect(find.text('下書きがありません'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '書く'));
    await _pumpUntil(
      tester,
      () => find.byType(TextField).evaluate().isNotEmpty,
    );

    await tester.enterText(find.byType(TextField), '機内モードで書いた下書き');
    await tester.pump();
    await tester.tap(find.text('保存'));

    await _pumpUntil(
      tester,
      () => find.text('機内モードで書いた下書き').evaluate().isNotEmpty,
    );
    final rows = await db.select(db.drafts).get();
    expect(rows.single.body, '機内モードで書いた下書き');
    expect(rows.single.state, 'local');

    await db.close();
  });

  testWidgets('Wi-Fi があるときの送信指示で notes/create が通り sent になる', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final tokens = SecureTokenStore();
    const tokenRef = 'ref-m2-send';
    await _seedAccount(db, 'm2', host: _stubHost, tokenRef: tokenRef);
    await tokens.write(tokenRef, 'stub-token-1');

    final accounts = AccountService(db: db, tokens: tokens);
    final drafts = DraftService(db: db);
    final draft = await drafts.create(accountId: 'm2', text: 'Wi-Fi で送る下書き');

    // 実機の ConnectivityManager を見る。ウィジェットテストのフェイクではない。
    final sync = SyncOrchestrator(
      drafts: drafts,
      accounts: accounts,
      gate: WifiNetworkGate(),
      tokens: tokens,
      allowInsecureLocal: true,
    );
    final home = HomeController(accounts, drafts, sync: sync);

    await tester.pumpWidget(
      StowStackSendApp(
        home: home,
        miAuth: MiAuthClient(),
        authorizationLauncher: (_) async {},
      ),
    );
    await _pumpUntil(tester, () => !home.loading);
    await _pumpUntil(
      tester,
      () => sync.wifiAvailable,
      timeout: const Duration(seconds: 30),
    );
    expect(find.text('Wi-Fi で送る下書き'), findsOneWidget);

    // 行のメニューから「送信」。
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('送信'));

    await _pumpUntil(
      tester,
      () async => (await drafts.find(draft.id))?.state == 'sent',
      timeout: const Duration(minutes: 2),
    );

    final row = (await drafts.find(draft.id))!;
    expect(row.sentNoteId, startsWith('stub-note-'));
    expect(row.sentAt, isNotNull);
    await _pumpUntil(
      tester,
      () => find.textContaining('送信済み ・').evaluate().isNotEmpty,
    );

    await tokens.delete(tokenRef);
    await db.close();
  });

  testWidgets('写真つきの下書きは送信時にアップロードされ、fileId が残る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final tokens = SecureTokenStore();
    const tokenRef = 'ref-m4-photo';
    await _seedAccount(db, 'm4', host: _stubHost, tokenRef: tokenRef);
    await tokens.write(tokenRef, 'stub-token-1');

    // 1x1 の PNG を端末の一時領域に置く（圧縮と multipart の経路を通す）。
    final dir = await Directory.systemTemp.createTemp('m4-photo');
    final file = File('${dir.path}/tiny.png')
      ..writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAIAAAAlC+aJAAAAdElEQVR42u3VsQ2AMAwEQIeRoEhDpk8DRWYyA0BBa+m+tKuTXvqWmfc44pU+V4l7u849KmeL4gEAAKgO6HN9Pqrc7QAAAACAHVAhAAAAADugQgAAAAB2QIUAAAAA7IAKAQAAANgBFQIAAACwAyoEAAAA8CsPvYeG5mzFVuEAAAAASUVORK5CYII=',
        ),
      );

    final accounts = AccountService(db: db, tokens: tokens);
    final drafts = DraftService(db: db);
    final draft = await drafts.create(
      accountId: 'm4',
      text: '写真つきの下書き',
      media: [
        DraftMedia(localPath: file.path, mime: 'image/png', alt: 'テスト'),
      ],
    );

    final sync = SyncOrchestrator(
      drafts: drafts,
      accounts: accounts,
      gate: WifiNetworkGate(),
      tokens: tokens,
      allowInsecureLocal: true,
    );

    await tester.pumpWidget(
      StowStackSendApp(
        home: HomeController(accounts, drafts, sync: sync),
        miAuth: MiAuthClient(),
        authorizationLauncher: (_) async {},
      ),
    );
    await _pumpUntil(
      tester,
      () => sync.wifiAvailable,
      timeout: const Duration(seconds: 30),
    );

    await sync.enqueue(draft.id);
    // 送信が終わる（sent / failed / blocked のどれか）まで待つ。
    await _pumpUntil(
      tester,
      () async {
        final state = (await drafts.find(draft.id))?.state;
        return state != null && state != 'local' && state != 'queued' && state != 'sending';
      },
      timeout: const Duration(minutes: 2),
    );

    final sent = (await drafts.find(draft.id))!;
    expect(sent.state, 'sent', reason: '${sent.lastErrorCode}: ${sent.lastErrorMessage}');
    expect(sent.sentNoteId, startsWith('stub-note-'));
    // アップロードで得た fileId が DB に書き戻っている（再アップロード防止）。
    final media = DraftMedia.decodeList(sent.mediaJson);
    expect(media, hasLength(1));
    expect(media.single.driveFileId, startsWith('stub-file-'));

    await dir.delete(recursive: true);
  });

  test('下書きは実 DB に残る', () async {
    final db = AppDatabase();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final accountId = 'persist-$stamp';
    await _seedAccount(db, accountId);
    final drafts = DraftService(db: db);
    await drafts.create(accountId: accountId, text: '閉じても残る');
    await db.close();

    final reopened = AppDatabase();
    final rows = await DraftService(db: reopened).listFor(accountId);
    expect(rows.single.body, '閉じても残る');
    await (reopened.delete(
      reopened.accounts,
    )..where((t) => t.id.equals(accountId))).go();
    await reopened.close();
  });

  test('AccountService がスタブに直結できる', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final service = AccountService(db: db, tokens: SecureTokenStore());
    final account = await service.addViaMiAuth(
      base: Uri.parse(_stubInput),
      session: 'direct',
    );
    expect(account.username, isNotEmpty);
    expect(account.host, _stubHost);
    await service.tokens.delete(account.tokenRef);
    await db.close();
  });

  test('Keystore 裏の secure storage に読み書きできる', () async {
    const storage = FlutterSecureStorage();
    const key = 'm0_probe';
    await storage.write(key: key, value: 'ok');
    expect(await storage.read(key: key), 'ok');
    await storage.delete(key: key);
    expect(await storage.read(key: key), isNull);
  });
}

Future<void> _seedAccount(
  AppDatabase db,
  String id, {
  String host = 'misskey.example',
  String tokenRef = '',
}) => db
    .into(db.accounts)
    .insert(
      AccountsCompanion.insert(
        id: id,
        host: host,
        userId: 'u-$id',
        username: 'nana',
        tokenRef: tokenRef.isEmpty ? 'ref-$id' : tokenRef,
        addedAt: 1,
        isPrimary: const Value(true),
      ),
    );

Future<void> _openAccounts(WidgetTester tester) async {
  await tester.tap(find.text('アカウントを追加'));
  await _pumpUntil(tester, () => find.text('アカウント').evaluate().isNotEmpty);
}

Future<void> _addAccount(WidgetTester tester, String host) async {
  final fab = find.byType(FloatingActionButton);
  if (fab.evaluate().isNotEmpty) {
    await tester.tap(fab);
  } else {
    await tester.tap(find.widgetWithText(FilledButton, 'アカウントを追加'));
  }
  await _pumpUntil(tester, () => find.byType(TextField).evaluate().isNotEmpty);

  await tester.enterText(find.byType(TextField), host);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(find.text('MiAuth で承認'));
}

Future<void> _pumpUntil(
  WidgetTester tester,
  FutureOr<bool> Function() condition, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (await condition()) {
      return;
    }
  }
  throw TestFailure('condition not met within $timeout');
}
