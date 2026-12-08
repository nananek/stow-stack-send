import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/emoji_cache.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/compose_screen.dart';

import 'support/fakes.dart';

void main() {
  Future<HomeController> makeHome(AppDatabase db) async {
    final tokens = MemoryTokenStore();
    await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
    await db
        .into(db.customEmojis)
        .insert(
          CustomEmojisCompanion.insert(
            host: 'misskey.example',
            name: 'blobcat',
            url: 'https://emoji.invalid/blobcat.png',
            cachedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    final home = HomeController(
      AccountService(db: db, tokens: tokens),
      DraftService(db: db),
      emojis: EmojiCache(db: db),
    );
    await home.load();
    return home;
  }

  String bodyOf(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField).first).controller!.text;

  testWidgets(': で候補が出て、選ぶとショートコードが入る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final home = await makeHome(db);

    await tester.pumpWidget(MaterialApp(home: ComposeScreen(controller: home)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'よる :blo');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('emoji-suggestions')), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('emoji-suggest-blobcat')),
    );
    await tester.pumpAndSettle();

    expect(bodyOf(tester), 'よる :blobcat:');
    // 閉じたので候補は消える。
    expect(find.byKey(const Key('emoji-suggestions')), findsNothing);
  });

  testWidgets('当たらない名前では候補を出さない', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final home = await makeHome(db);

    await tester.pumpWidget(MaterialApp(home: ComposeScreen(controller: home)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'よる :zzz');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('emoji-suggestions')), findsNothing);
  });

  testWidgets('プレビューでカスタム絵文字が画像になる', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final home = await makeHome(db);

    await tester.pumpWidget(MaterialApp(home: ComposeScreen(controller: home)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, ':blobcat: だよ');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('compose-preview-toggle')));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            (w.image as NetworkImage).url == 'https://emoji.invalid/blobcat.png',
      ),
      findsOneWidget,
    );
  });
}
