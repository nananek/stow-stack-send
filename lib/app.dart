import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/accounts_controller.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/accounts_screen.dart';

class StowStackSendApp extends StatelessWidget {
  const StowStackSendApp({
    super.key,
    required this.controller,
    required this.miAuth,
    this.authorizationLauncher,
  });

  final AccountsController controller;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stow Stack Send',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3E6B8A),
        brightness: Brightness.light,
      ),
      locale: const Locale('ja'),
      supportedLocales: const [Locale('ja')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AccountsScreen(
        controller: controller,
        miAuth: miAuth,
        authorizationLauncher: authorizationLauncher,
      ),
    );
  }
}
