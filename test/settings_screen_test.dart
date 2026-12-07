import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/settings_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('通知セクションの変更が設定とコントローラに残る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = SettingsService(db);
    final controller = HomeController(
      AccountService(db: db, tokens: MemoryTokenStore()),
      DraftService(db: db),
      settings: settings,
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: SettingsScreen(controller: controller),
      ),
    );

    expect(find.text('通知'), findsOneWidget);
    expect(controller.reactionsEnabled, isTrue);

    await tester.tap(find.text('リアクションと返信'));
    await tester.pumpAndSettle();
    expect(controller.reactionsEnabled, isFalse);
    expect(await settings.reactionsEnabled(), isFalse);

    // オフの間は相手の選択を開かない。戻してから選ぶ。
    await tester.tap(find.text('リアクションと返信'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('リアクションを表示する相手'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ReactionDisplayPolicy.following.label));
    await tester.pumpAndSettle();

    expect(controller.reactionDisplayPolicy, ReactionDisplayPolicy.following);
    expect(
      await settings.reactionDisplayPolicy(),
      ReactionDisplayPolicy.following,
    );

    await tester.tap(find.text('下書きスタックの通知'));
    await tester.pumpAndSettle();
    expect(controller.draftStackEnabled, isFalse);
    expect(await settings.draftStackEnabled(), isFalse);
  });
}
