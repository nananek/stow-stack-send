import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/home_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';

class StowStackSendApp extends StatelessWidget {
  const StowStackSendApp({
    super.key,
    required this.home,
    required this.miAuth,
    this.authorizationLauncher,
  });

  final HomeController home;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stow Stack Send',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('ja'),
      supportedLocales: const [Locale('ja')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeScreen(
        controller: home,
        miAuth: miAuth,
        authorizationLauncher: authorizationLauncher,
      ),
    );
  }
}
