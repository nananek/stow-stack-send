import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/accounts_controller.dart';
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
    final controller = AccountsController(
      AccountService(db: db, tokens: _MemoryTokenStore()),
    );

    await tester.pumpWidget(
      StowStackSendApp(
        controller: controller,
        miAuth: MiAuthClient(dio: defaultDio()),
      ),
    );

    await tester.runAsync(() async {
      while (controller.loading) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pump();

    expect(find.text('アカウントがありません'), findsOneWidget);
    expect(find.text('アカウントを追加'), findsOneWidget);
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
