/// クールタイムの計算（design §6.2）。
///
/// 純粋関数だけ。時計は呼び出し側が ms で渡す。
library;

/// リアクション通知のクールタイム（design §6.2。既定 15 分）。
const Duration reactionCooldown = Duration(minutes: 15);

/// 投稿からのクールタイム明け（ms）。
///
/// `lastPostedAt + cooldown` と `cooldownUntil`（キャッシュ）の大きい方。
/// どちらも無ければ 0（＝待たない）。
int cooldownUntil({
  int? lastPostedAt,
  int? cooldownUntilCache,
  Duration cooldown = reactionCooldown,
}) {
  final fromPost =
      lastPostedAt == null ? 0 : lastPostedAt + cooldown.inMilliseconds;
  final cached = cooldownUntilCache ?? 0;
  return fromPost > cached ? fromPost : cached;
}

/// 1 つのノートの通知を出してよい時刻（ms）。
///
/// `max(cooldownUntil, earliestEventAt + 15 分)`。最初の反応から 15 分待つのは、
/// 後追いプローブ（design §7.1）の完了を待つため。プローブは M6 なので、いまは
/// 時刻だけを揃えておく。
int noteNotificationReadyAt({
  required int earliestEventAt,
  required int cooldownUntilAt,
  Duration probeDelay = reactionCooldown,
}) {
  final fromEvent = earliestEventAt + probeDelay.inMilliseconds;
  return fromEvent > cooldownUntilAt ? fromEvent : cooldownUntilAt;
}

/// ちょうど満了した時刻は「出してよい」。
bool isNotificationReady({required int now, required int readyAt}) =>
    now >= readyAt;
