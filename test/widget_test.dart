import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';
import 'package:stowstacksend/presentation/add_account_screen.dart';

class _MemoryTokenStore implements TokenStore {
  final Map<String, String> values = {};

  @override
  Future<void> write(String ref, String token) async => values[ref] = token;

  @override
  Future<String?> read(String ref) async => values[ref];

  @override
  Future<void> delete(String ref) async => values.remove(ref);
}

void main() {
  testWidgets('アカウントが無ければ追加を促す', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final home = HomeController(
      AccountService(db: db, tokens: _MemoryTokenStore()),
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

    expect(find.text('アカウントがありません'), findsOneWidget);
    // 切り替えボタンは既定のアイコン + 案内。
    expect(find.text('ここを押してログイン…'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.text('アカウントを追加'), findsOneWidget);
  });

  testWidgets('アカウントがあれば下書き一覧と書くボタンが出る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final accounts = AccountService(db: db, tokens: _MemoryTokenStore());
    final drafts = DraftService(db: db);
    final account = await accounts.db
        .into(accounts.db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: 'a1',
            host: 'misskey.example',
            userId: 'u1',
            username: 'nana',
            tokenRef: 'ref',
            addedAt: 1,
            isPrimary: const Value(true),
          ),
        );
    expect(account, 1);
    await drafts.create(accountId: 'a1', text: '機内モードで書いた下書き');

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

    expect(find.text('@nana@misskey.example'), findsOneWidget);
    expect(find.text('機内モードで書いた下書き'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('ホスト名が不正ならエラーを出す', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final service = AccountService(db: db, tokens: _MemoryTokenStore());
    final miAuth = MiAuthClient(dio: defaultDio());

    await tester.pumpWidget(
      MaterialApp(
        home: AddAccountScreen(service: service, miAuth: miAuth),
      ),
    );

    await tester.enterText(find.byType(TextField), 'http://example.com');
    await tester.tap(find.text('MiAuth で承認'));
    await tester.pump();

    expect(find.text('インスタンスのホスト名を入れてください'), findsOneWidget);
  });
}
