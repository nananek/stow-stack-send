import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/network/wifi_network_gate.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase();
  final miAuth = MiAuthClient();
  final accounts = AccountService(
    db: db,
    tokens: SecureTokenStore(),
    miAuth: miAuth,
    allowInsecureLocal: kDebugMode,
  );
  final settings = SettingsService(db);
  final drafts = DraftService(db: db);
  final sync = SyncOrchestrator(
    drafts: drafts,
    accounts: accounts,
    gate: WifiNetworkGate(),
    // デバッグビルドだけ、ループバックへの平文 http を許す（M0 と同じ扱い）。
    allowInsecureLocal: kDebugMode,
  );

  runApp(
    StowStackSendApp(
      home: HomeController(accounts, drafts, settings: settings, sync: sync),
      miAuth: miAuth,
    ),
  );
}
