// 端末で実際に通知が出ることを確かめる（プラグイン・チャンネル・本文まで通す）。
//
//   python3 tool/stub_misskey.py --port 8000 &   # 不要（通信しない）
//   flutter test integration_test/notification_test.dart -d emulator-5558
//
// 実行後、ホスト側で `adb shell dumpsys notification --noredact | grep -i stowstacksend`
// を見ると、実際に通知が積まれていることを確認できる。

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stowstacksend/application/notification_presenter.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/notify/flutter_local_notifier.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('リアクションの通知が端末に出る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.now();
    final createdAt = now
        .subtract(const Duration(minutes: 30))
        .millisecondsSinceEpoch;

    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: 'a1',
            host: 'misskey.example',
            userId: 'me',
            username: 'nana',
            tokenRef: 'ref-a1',
            addedAt: createdAt,
            isPrimary: const Value(true),
          ),
        );
    // 相互フォローにして、既定のポリシーで表示されるようにする。
    await db
        .into(db.relations)
        .insert(
          RelationsCompanion.insert(
            accountId: 'a1',
            userId: 'u1',
            isFollowing: const Value(true),
            isFollowed: const Value(true),
            cachedAt: createdAt,
          ),
        );
    await db
        .into(db.notifications)
        .insert(
          NotificationsCompanion.insert(
            id: 'a1:n1',
            accountId: 'a1',
            notificationId: 'n1',
            type: 'reaction',
            userId: const Value('u1'),
            noteId: const Value('note-1'),
            myNoteId: const Value('note-1'),
            reaction: const Value('🎉'),
            payloadJson: jsonEncode(<String, dynamic>{
              'id': 'n1',
              'type': 'reaction',
              'createdAt': DateTime.fromMillisecondsSinceEpoch(
                createdAt,
                isUtc: true,
              ).toIso8601String(),
              'user': <String, dynamic>{
                'id': 'u1',
                'username': 'kaze',
                'host': null,
              },
              'note': <String, dynamic>{
                'id': 'note-1',
                'text': 'テスト用のノート',
              },
            }),
            createdAt: createdAt,
            fetchedAt: createdAt,
          ),
        );

    final notifier = FlutterLocalNotifier();
    await notifier.initialize();
    await notifier.requestPermission();

    final presenter = NotificationPresenter(
      db: db,
      settings: SettingsService(db),
      relations: RelationCache(db: db, tokens: SecureTokenStore()),
      notifier: notifier,
    );

    final result = await presenter.present(allowNetwork: false);
    expect(result.shown, 1);

    // 端末の通知シェードに載るのを待つ。ホスト側から dumpsys で確認できるよう、
    // 少しの間だけアプリを残す（テスト終了時にアプリはアンインストールされる）。
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 40)),
    );
  });
}
