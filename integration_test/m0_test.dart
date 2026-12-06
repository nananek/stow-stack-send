// M0 の受け入れ確認。ホストで動くスタブ (tool/stub_misskey.py) に対して、
// エミュレータ上の実アプリで MiAuth → i → 一覧まで通す。
//
//   python3 tool/stub_misskey.py --port 8000 &
//   flutter test integration_test/m0_test.dart -d emulator-5558
//
// スタブは check のたびに別のユーザーを返すので、期待する名前は
// 追加後の controller から取る（固定の名前を書かない）。

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/accounts_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

const _stubHost = '10.0.2.2:8000';
const _stubInput = 'http://$_stubHost';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MiAuth で 2 アカウントを追加して一覧に並ぶ', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final tokens = SecureTokenStore();
    final controller = AccountsController(
      AccountService(db: db, tokens: tokens),
    );

    await tester.pumpWidget(
      StowStackSendApp(
        controller: controller,
        miAuth: MiAuthClient(),
        // 承認ページは開かない。ブラウザが前面に出ると pump が止まるため。
        authorizationLauncher: (_) async {},
      ),
    );
    await _pumpUntil(tester, () => !controller.loading);
    expect(find.text('アカウントがありません'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'アカウントを追加'), findsOneWidget);

    // 1 人目: 空の一覧から追加する
    await _addAccount(tester, _stubInput);
    await _pumpUntil(
      tester,
      () => controller.accounts.isNotEmpty,
      timeout: const Duration(seconds: 30),
    );
    await tester.pump();
    expect(controller.accounts, hasLength(1));
    final first = controller.accounts.single;
    expect(first.host, _stubHost);
    expect(first.isPrimary, isTrue);
    expect(find.text('@${first.username}@$_stubHost'), findsOneWidget);
    expect(await tokens.read(first.tokenRef), startsWith('stub-token-'));

    // 2 人目: FAB から追加する
    await _addAccount(tester, _stubInput);
    await _pumpUntil(
      tester,
      () => controller.accounts.length == 2,
      timeout: const Duration(seconds: 30),
    );
    await tester.pump();
    for (final account in controller.accounts) {
      expect(find.text('@${account.username}@$_stubHost'), findsOneWidget);
    }
    expect(controller.accounts.where((a) => a.isPrimary), hasLength(1));

    final rows = await db.select(db.accounts).get();
    expect(rows, hasLength(2));
    expect(rows.where((r) => r.isPrimary), hasLength(1));

    // 後始末: 追加したトークンを消す
    for (final row in rows) {
      await tokens.delete(row.tokenRef);
    }
    await db.close();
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

  test('ファイル DB はプロセスをまたいで残る', () async {
    final dir = await Directory.systemTemp.createTemp('stow_db');
    final file = File('${dir.path}/stow.sqlite');

    final first = AppDatabase.forTesting(NativeDatabase(file));
    await first
        .into(first.accounts)
        .insert(
          AccountsCompanion.insert(
            id: 'persisted',
            host: 'misskey.example',
            userId: 'u',
            username: 'nana',
            tokenRef: 'ref',
            addedAt: 1,
          ),
        );
    await first.close();

    final second = AppDatabase.forTesting(NativeDatabase(file));
    final rows = await second.select(second.accounts).get();
    await second.close();
    await dir.delete(recursive: true);

    expect(rows.single.id, 'persisted');
  });

  test('drift_flutter の実 DB を端末上で開ける', () async {
    final db = AppDatabase();
    final id = 'm0-probe-${DateTime.now().microsecondsSinceEpoch}';
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: id,
            host: 'probe.example',
            userId: 'probe',
            username: 'probe',
            tokenRef: 'probe',
            addedAt: 0,
          ),
        );
    final row = await (db.select(
      db.accounts,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(row.host, 'probe.example');
    await (db.delete(db.accounts)..where((t) => t.id.equals(id))).go();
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
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (condition()) {
      return;
    }
  }
  throw TestFailure('condition not met within $timeout');
}
