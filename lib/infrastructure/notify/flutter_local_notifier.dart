import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:stowstacksend/infrastructure/notify/local_notifier.dart';

/// `flutter_local_notifications` の薄いラッパー。
///
/// チャンネルの重要度とロック画面の見せ方だけをここで決める。本文の組み立ては
/// [LocalNotification] を作る側（application）の仕事。
class FlutterLocalNotifier implements LocalNotifier {
  FlutterLocalNotifier({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// 通知の許可（Android 13 以降の POST_NOTIFICATIONS）。初回だけ聞かれる。
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> initialize({void Function(String? payload)? onTap}) async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) =>
          onTap?.call(response.payload),
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    // design §6.1: stow は低重要度・サイレント、reactions は既定。
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        'stow',
        '下書きと同期',
        description: 'Wi-Fi が戻ったときの下書きの件数と、送信の失敗',
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        'reactions',
        'リアクションと返信',
        description: '自分のノートへのリアクション・返信・引用',
        importance: Importance.defaultImportance,
      ),
    );
  }

  @override
  Future<void> show(LocalNotification notification) async {
    final isStow =
        notification.channel == LocalNotificationChannel.stow;
    final details = AndroidNotificationDetails(
      notification.channel.id,
      notification.channel.name,
      importance: isStow ? Importance.low : Importance.defaultImportance,
      priority: isStow ? Priority.low : Priority.defaultPriority,
      playSound: !isStow,
      enableVibration: !isStow,
      silent: isStow,
      // CW 付きはロック画面で本文を伏せる（design §6.5）。
      visibility: notification.privacy == LocalNotificationPrivacy.cw
          ? NotificationVisibility.private
          : NotificationVisibility.public,
      groupKey: notification.groupKey,
      onlyAlertOnce: notification.onlyAlertOnce,
      styleInformation: notification.lines.isEmpty
          ? null
          : InboxStyleInformation(
              notification.lines,
              contentTitle: notification.title,
              summaryText: notification.body,
            ),
      autoCancel: true,
    );
    await _plugin.show(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(android: details),
      payload: notification.payload,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
