import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/app.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/accounts_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final miAuth = MiAuthClient();
  final service = AccountService(
    db: AppDatabase(),
    tokens: SecureTokenStore(),
    miAuth: miAuth,
  );

  runApp(
    StowStackSendApp(controller: AccountsController(service), miAuth: miAuth),
  );
}
