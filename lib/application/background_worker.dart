import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:stowstacksend/application/notification_presenter.dart';
import 'package:stowstacksend/application/notification_service.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/notify/flutter_local_notifier.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';
import 'package:workmanager/workmanager.dart';

/// 15 分ごとの通知取得（design §11.2）。Wi-Fi（従量制でない回線）のときだけ走る。
const backgroundNotificationTask = 'notifications';

/// WorkManager の入口。アプリとは別の isolate で動くので、依存はここで組み直す。
@pragma('vm:entry-point')
void backgroundCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != backgroundNotificationTask) {
      return true;
    }
    try {
      await runBackgroundNotificationFetch();
      return true;
    } catch (e) {
      // 次の周期で取り直す。未処理のぶんはカーソルが進んでいないので残る。
      debugPrint('background notification fetch failed: $e');
      return false;
    }
  });
}

/// 取得と提示を 1 巡だけ行う。テストからも呼べるよう、プラグインの外に置く。
Future<void> runBackgroundNotificationFetch() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase();
  final tokens = SecureTokenStore();
  final settings = SettingsService(db);
  final notifier = FlutterLocalNotifier();
  try {
    await notifier.initialize();
    final service = NotificationService(
      db: db,
      tokens: tokens,
      allowInsecureLocal: kDebugMode,
    );
    final presenter = NotificationPresenter(
      db: db,
      settings: settings,
      relations: RelationCache(
        db: db,
        tokens: tokens,
        allowInsecureLocal: kDebugMode,
      ),
      notifier: notifier,
    );

    final accounts = await db.select(db.accounts).get();
    for (final account in accounts) {
      try {
        await service.fetch(account);
      } catch (_) {
        // 1 アカウントの失敗で他を止めない。カーソルは進んでいない。
      }
    }
    // 取得済みのぶんを提示する（回線の確認は WorkManager の制約に任せる）。
    await presenter.present(allowNetwork: false);
  } finally {
    await db.close();
  }
}

/// 定期実行を登録する。起動時に 1 回呼ぶ。失敗してもアプリは動かす。
Future<void> scheduleBackgroundNotifications() async {
  try {
    await Workmanager().initialize(backgroundCallbackDispatcher);
    await Workmanager().registerPeriodicTask(
      'notifications-15m',
      backgroundNotificationTask,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.unmetered),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } catch (e) {
    debugPrint('could not schedule background notifications: $e');
  }
}
