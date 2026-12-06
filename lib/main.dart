import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase();
  final miAuth = MiAuthClient();
  final accounts = AccountService(
    db: db,
    tokens: SecureTokenStore(),
    miAuth: miAuth,
  );
  final drafts = DraftService(db: db);

  runApp(
    StowStackSendApp(home: HomeController(accounts, drafts), miAuth: miAuth),
  );
}
