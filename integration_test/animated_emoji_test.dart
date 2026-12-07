// アニメーション絵文字（GIF / WebP / APNG）が端末で復号できるかを見る。
//
//   python3 tool/stub_misskey.py --port 8000
//   flutter test integration_test/animated_emoji_test.dart -d emulator-5558
//
// ウィジェットを挟まず、`dart:ui` のコーデックにそのまま渡す。
// Flutter がその形式を扱えるかどうかだけを見たいため。

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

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

const _base = 'http://10.0.2.2:8000/emoji';

Future<(int, Object?)> _probe(String url) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response) {
      builder.add(chunk);
    }
    final codec = await ui.instantiateImageCodec(builder.takeBytes());
    final frame = await codec.getNextFrame();
    final height = frame.image.height;
    return (codec.frameCount, height > 0 ? null : 'empty');
  } catch (e) {
    return (0, e);
  } finally {
    client.close(force: true);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final file in ['emogif.gif', 'emowebp.webp', 'emoapng.png']) {
    testWidgets('$file を復号できる', (tester) async {
      final (frames, error) = await _probe('$_base/$file');
      // ignore: avoid_print
      print('DECODE $file frames=$frames error=$error');
      expect(error, isNull, reason: '$file が復号できない: $error');
      expect(frames, greaterThan(0));
    });
  }

  testWidgets('アニメーション絵文字がノート詳細で画像として出る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: 'ani',
            host: '10.0.2.2:8000',
            userId: 'u-ani',
            username: 'ani',
            tokenRef: 'ref-ani',
            addedAt: 1,
            isPrimary: const Value(true),
          ),
        );
    for (final (index, name) in ['emogif', 'emowebp', 'emoapng'].indexed) {
      await db
          .into(db.notifications)
          .insert(
            NotificationsCompanion.insert(
              id: 'n$index',
              accountId: 'ani',
              notificationId: 'srv-$index',
              type: 'reaction',
              userId: Value('u-$index'),
              noteId: Value('note-ani'),
              myNoteId: const Value('note-ani'),
              reaction: Value(':$name:'),
              payloadJson: '{"note":{"id":"note-ani","text":"アニメ絵文字"},'
                  '"user":{"id":"u-$index","username":"u$index"}}',
              createdAt: 1,
              fetchedAt: 1,
            ),
          );
    }
    final account = await (db.select(
      db.accounts,
    )..where((t) => t.id.equals('ani'))).getSingle();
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
          myNoteId: 'note-ani',
        ),
      ),
    );

    var images = 0;
    for (var i = 0; i < 80 && images < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      images = find
          .byWidgetPredicate(
            (w) =>
                w is Image &&
                (w.image as NetworkImage).url.contains('10.0.2.2:8000/emoji/'),
          )
          .evaluate()
          .length;
    }
    expect(images, 3, reason: 'アニメーション絵文字が画像になっていない');
  });
}
