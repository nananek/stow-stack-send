/// ローカル通知の口（design §6.1）。
///
/// プラグイン（`flutter_local_notifications`）はこの裏側だけに置く。テストと
/// アプリのロジックは [LocalNotifier] と [LocalNotification] だけを見る。
library;

/// 通知チャンネル（design §6.1）。
enum LocalNotificationChannel {
  /// 下書きスタックと同期失敗。低重要度・サイレント。
  stow('stow', '下書きと同期'),

  /// リアクションと返信。既定の重要度で音を鳴らす。
  reactions('reactions', 'リアクションと返信');

  const LocalNotificationChannel(this.id, this.name);

  /// Android のチャンネル ID。一度作ったら変えない。
  final String id;

  /// 設定画面に出るチャンネル名。
  final String name;
}

/// ロック画面での見せ方（design §6.5）。
enum LocalNotificationPrivacy {
  /// 本文をそのまま出す。
  normal,

  /// CW 付き。ロック画面では本文を伏せ、CW だけを出す。
  cw,
}

/// 通知 ID。Android の通知 ID は 32bit。
///
/// 下書きスタックと同期失敗は固定 ID（design §6.1）。リアクションはノートごとに
/// `note_notifications` 表で Stable な ID を払い出すので、ここでは開始値だけ持つ。
abstract final class NotificationIds {
  /// 下書きスタック。1 通だけ出し、更新する。
  static const int draftStack = 1001;

  /// 同期失敗（送信トランザクションの終了時）。1 通だけ出す。
  static const int syncFailure = 1002;

  /// ノートの反応。ここから上を払い出す（design §9.9）。
  static const int reactionBase = 2000;
}

/// 1 通ぶんの表示内容。プラグインの型を持たない。
class LocalNotification {
  const LocalNotification({
    required this.id,
    required this.channel,
    required this.title,
    required this.body,
    this.lines = const <String>[],
    this.payload,
    this.groupKey,
    this.onlyAlertOnce = false,
    this.privacy = LocalNotificationPrivacy.normal,
  });

  final int id;
  final LocalNotificationChannel channel;
  final String title;
  final String body;

  /// InboxStyle で並べる行。空なら [body] だけの 1 通になる。
  /// 下書きスタックのアカウント別セクションに使う。
  final List<String> lines;

  /// タップ時に渡す文字列。いまはノート ID を入れるだけ。
  final String? payload;

  /// Android のグループ。同じアカウントのスタックをまとめるのに使う。
  final String? groupKey;

  /// 同じ ID を更新するときは true。鳴らし直さない。
  final bool onlyAlertOnce;

  final LocalNotificationPrivacy privacy;
}

/// 通知を出す口。テストではフェイクに差し替える。
abstract class LocalNotifier {
  /// チャンネルを作り、タップの受け口を繋ぐ。起動時に 1 回。
  Future<void> initialize({void Function(String? payload)? onTap});

  /// 出す。同じ [LocalNotification.id] があれば置き換える。
  Future<void> show(LocalNotification notification);

  /// 取り下げる。
  Future<void> cancel(int id);
}
