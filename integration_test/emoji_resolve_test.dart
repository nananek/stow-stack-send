// 端末（エミュレータ）から実 Misskey に繋いで、カスタム絵文字が解決されるかを見る。
//
//   (host) tool/misskey-e2e/start.sh          # 実 Misskey を立てる
//   (host) tool/misskey-e2e/seed-emoji.sh     # stowblob を入れる
//   flutter test integration_test/emoji_resolve_test.dart -d emulator-5558
//
// 端末からホストへは 10.0.2.2 で届く。解決結果（画像 URL）をそのまま確かめる。

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/emoji_cache.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/note_reactions_screen.dart';
import 'package:stowstacksend/presentation/notifications_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';

const _host = '10.0.2.2:3000';
const _emojiName = 'stowblob';
const _emojiUrl = 'http://$_host/emoji/stowblob.png';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('実インスタンスのカスタム絵文字が画像になり、ピッカーにも並ぶ', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: 'e2e',
            host: _host,
            userId: 'u-e2e',
            username: 'e2e',
            tokenRef: 'ref-e2e',
            addedAt: 1,
            isPrimary: const Value(true),
          ),
        );
    await db
        .into(db.notifications)
        .insert(
          NotificationsCompanion.insert(
            id: 'n1',
            accountId: 'e2e',
            notificationId: 'srv-1',
            type: 'reaction',
            userId: const Value('u-other'),
            noteId: const Value('note-e2e'),
            myNoteId: const Value('note-e2e'),
            reaction: const Value(':$_emojiName:'),
            payloadJson: '{"note":{"id":"note-e2e","text":"絵文字のテスト"},'
                '"user":{"id":"u-other","username":"other","name":"おとさん",'
                '"avatarUrl":"http://10.0.2.2:8000/emoji/emogif.gif"}}',
            createdAt: 1,
            fetchedAt: 1,
          ),
        );

    final account = await (db.select(
      db.accounts,
    )..where((t) => t.id.equals('e2e'))).getSingle();
    final emojis = EmojiCache(db: db, allowInsecureLocal: true);
    // 既定は「相互フォロー」で、関係が分からない相手の反応は隠れる。
    final settings = SettingsService(db);
    await settings.setReactionDisplayPolicy(ReactionDisplayPolicy.all);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: NoteReactionsScreen(
          deps: NotificationScreenDeps(
            db: db,
            emojis: emojis,
            settings: settings,
          ),
          account: account,
          myNoteId: 'note-e2e',
        ),
      ),
    );

    // `/api/emojis` の取得と描画を待つ。
    var found = false;
    for (var i = 0; i < 60 && !found; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      found = find
          .byWidgetPredicate(
            (w) => w is Image && (w.image as NetworkImage).url.contains(
              '/emoji/$_emojiName.png',
            ),
          )
          .evaluate()
          .isNotEmpty;
    }
    if (!found) {
      final urls = find
          .byType(Image)
          .evaluate()
          .map((e) => (e.widget as Image).image)
          .toList();
      final texts = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data)
          .whereType<String>()
          .toList();
      // ignore: avoid_print
      print('IMAGES=$urls');
      // ignore: avoid_print
      print('TEXTS=$texts');
    }
    expect(
      found,
      isTrue,
      reason: 'リアクション / 本文のどこにも $_emojiUrl が出ていない',
    );

    // 一覧のアイコンと表示名（グレーの小さい字）。
    expect(find.text('おとさん'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            (w.image as NetworkImage).url ==
                'http://10.0.2.2:8000/emoji/emogif.gif',
      ),
      findsOneWidget,
    );
  });

  testWidgets('リモートの絵文字（name@host）も解決する', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: 'e2e',
            host: _host,
            userId: 'u-e2e',
            username: 'e2e',
            tokenRef: 'ref-e2e',
            addedAt: 1,
            isPrimary: const Value(true),
          ),
        );
    // 実際にユーザーから報告のあったリモート絵文字。
    const remoteReaction = ':ablobcatpnd_tsuntsun@mi.tomadoi.com:';
    await db
        .into(db.notifications)
        .insert(
          NotificationsCompanion.insert(
            id: 'n-remote',
            accountId: 'e2e',
            notificationId: 'srv-remote',
            type: 'reaction',
            userId: const Value('u-other'),
            noteId: const Value('note-remote'),
            myNoteId: const Value('note-remote'),
            reaction: const Value(remoteReaction),
            payloadJson: '{"note":{"id":"note-remote","text":"リモート"},'
                '"user":{"id":"u-other","username":"other"}}',
            createdAt: 1,
            fetchedAt: 1,
          ),
        );
    final account = await (db.select(
      db.accounts,
    )..where((t) => t.id.equals('e2e'))).getSingle();
    final settings = SettingsService(db);
    await settings.setReactionDisplayPolicy(ReactionDisplayPolicy.all);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: NoteReactionsScreen(
          deps: NotificationScreenDeps(
            db: db,
            settings: settings,
            emojis: EmojiCache(db: db, allowInsecureLocal: true),
          ),
          account: account,
          myNoteId: 'note-remote',
        ),
      ),
    );

    var found = false;
    for (var i = 0; i < 120 && !found; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      found = find
          .byWidgetPredicate(
            (w) =>
                w is Image &&
                (w.image as NetworkImage).url.contains('tomadoi.com'),
          )
          .evaluate()
          .isNotEmpty;
    }
    if (!found) {
      final texts = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data)
          .whereType<String>()
          .toList();
      // ignore: avoid_print
      print('REMOTE_TEXTS=$texts');
    }
    expect(found, isTrue, reason: 'リモート絵文字が画像になっていない');
  });
}
