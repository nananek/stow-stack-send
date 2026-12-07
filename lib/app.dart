import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/home_screen.dart';
import 'package:stowstacksend/presentation/notifications_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';

class StowStackSendApp extends StatelessWidget {
  const StowStackSendApp({
    super.key,
    required this.home,
    required this.miAuth,
    this.authorizationLauncher,
    this.notificationDeps,
    this.navigatorKey,
  });

  final HomeController home;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  /// 通知一覧・詳細の依存。null ならホームが DB だけを渡して開く。
  final NotificationScreenDeps? notificationDeps;

  /// OS 通知のタップから画面を開くためのキー。
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stow Stack Send',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: buildAppTheme(),
      locale: const Locale('ja'),
      supportedLocales: const [Locale('ja')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeScreen(
        controller: home,
        miAuth: miAuth,
        authorizationLauncher: authorizationLauncher,
        notificationDeps: notificationDeps,
      ),
    );
  }
}
