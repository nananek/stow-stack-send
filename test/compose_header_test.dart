import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/compose_screen.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('書く画面に選択中のアカウントが出て、CW は下にある', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final tokens = MemoryTokenStore();
    await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);

    final settings = SettingsService(db);
    await settings.setDefaultLocalOnly(value: true);
    await settings.setDefaultVisibility(DraftVisibility.followers);
    final home = HomeController(
      AccountService(db: db, tokens: tokens),
      DraftService(db: db),
      settings: settings,
    );
    await home.load();

    await tester.pumpWidget(
      MaterialApp(home: ComposeScreen(controller: home)),
    );
    await tester.pump();

    // ヘッダに選択中のアカウント（ハンドル）が出る。
    expect(find.textContaining('@'), findsWidgets);

    // 本文より下に CW がある（画面外にあるので、出るまでスクロールする）。
    final body = tester.getTopLeft(find.byType(TextField).first);
    await tester.scrollUntilVisible(
      find.text('CW'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    final cw = tester.getTopLeft(find.text('CW'));
    expect(cw.dy, greaterThanOrEqualTo(body.dy));

    // 設定の初期値が効いている（ローカル限定オン・フォロワー）。
    await tester.scrollUntilVisible(
      find.widgetWithText(SwitchListTile, 'ローカル限定'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final localOnly = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'ローカル限定'),
    );
    expect(localOnly.value, isTrue);
  });
}
