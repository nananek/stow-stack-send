// 端末でタイムラインを開き、自分のノートが絵文字・画像つきで出るかを見る。
//
//   tmux new-session -d -s stub "cd ~/repos/stow-stack-send && python3 tool/stub_misskey.py --port 8000"
//   flutter test integration_test/timeline_device_test.dart -d emulator-5558

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('タイムラインに自分のノートが出る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final tokens = SecureTokenStore();
    const tokenRef = 'ref-timeline';
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: 'tl',
            host: '10.0.2.2:8000',
            userId: 'stub-user-1',
            username: 'nana',
            tokenRef: tokenRef,
            addedAt: 1,
            isPrimary: const Value(true),
          ),
        );
    await tokens.write(tokenRef, 'stub-token-1');

    final accounts = AccountService(db: db, tokens: tokens);
    final home = HomeController(accounts, DraftService(db: db));
    await home.load();

    await tester.pumpWidget(
      StowStackSendApp(
        home: home,
        miAuth: MiAuthClient(),
        authorizationLauncher: (_) async {},
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-timeline')));
    await tester.pumpAndSettle();

    expect(find.text('タイムライン'), findsOneWidget);
    // 一覧の取得を待つ。
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.textContaining('ひとつめのノート').evaluate().isNotEmpty) {
        break;
      }
    }
    expect(find.textContaining('ひとつめのノート'), findsOneWidget);
    expect(find.textContaining('ふたつめのノート'), findsOneWidget);
    // 本文のカスタム絵文字が画像になる。
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            (w.image as NetworkImage).url.contains('/emoji/emogif.gif'),
      ),
      findsWidgets,
    );

    await tokens.delete(tokenRef);
    await db.close();
  });
}
