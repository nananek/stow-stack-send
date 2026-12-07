import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/background_worker.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/note_probe.dart';
import 'package:stowstacksend/application/notification_coordinator.dart';
import 'package:stowstacksend/application/notification_presenter.dart';
import 'package:stowstacksend/application/notification_service.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/network/wifi_network_gate.dart';
import 'package:stowstacksend/infrastructure/notify/flutter_local_notifier.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase();
  final miAuth = MiAuthClient();
  final tokens = SecureTokenStore();
  final accounts = AccountService(
    db: db,
    tokens: tokens,
    miAuth: miAuth,
    allowInsecureLocal: kDebugMode,
  );
  final settings = SettingsService(db);
  final drafts = DraftService(db: db);
  final notifier = FlutterLocalNotifier();
  final sync = SyncOrchestrator(
    drafts: drafts,
    accounts: accounts,
    gate: WifiNetworkGate(),
    // デバッグビルドだけ、ループバックへの平文 http を許す（M0 と同じ扱い）。
    allowInsecureLocal: kDebugMode,
    notifier: notifier,
    settings: settings,
  );

  // 通知はタップでアプリを前面に出すだけ。本文の組み立ては presenter の仕事。
  try {
    await notifier.initialize(onTap: (_) {});
  } catch (_) {
    // 通知が使えない環境でも、下書きと送信は動かす。
  }

  final notificationService = NotificationService(
    db: db,
    tokens: tokens,
    allowInsecureLocal: kDebugMode,
  );
  final relationCache = RelationCache(
    db: db,
    tokens: tokens,
    allowInsecureLocal: kDebugMode,
  );
  final noteProbe = NoteProbeService(
    db: db,
    tokens: tokens,
    relations: relationCache,
    settings: settings,
    allowInsecureLocal: kDebugMode,
  );
  final presenter = NotificationPresenter(
    db: db,
    settings: settings,
    relations: relationCache,
    notifier: notifier,
    followUps: noteProbe,
  );
  final coordinator = NotificationCoordinator(
    db: db,
    notifications: notificationService,
    presenter: presenter,
    probe: noteProbe,
    sync: sync,
    wifiAvailable: () => sync.wifiAvailable,
  );

  runApp(
    StowStackSendApp(
      home: HomeController(accounts, drafts, settings: settings, sync: sync),
      miAuth: miAuth,
    ),
  );

  // 起動時に保存済みを提示し、回線の復帰を待ち受ける（design §11.2）。
  coordinator.start();

  // 許可の確認は画面を止めない（ダイアログが閉じるまで待つと起動が固まる）。
  unawaited(notifier.requestPermission());

  // 15 分ごとの取得（アプリが閉じていても動く）。
  await scheduleBackgroundNotifications();
}
