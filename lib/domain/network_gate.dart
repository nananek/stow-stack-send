/// 送信してよい回線かどうかの判定（design §3.3 / §11.2）。
///
/// 実機では `ConnectivityManager` を見る実装（infrastructure）を、
/// テストではフェイクを差し込む。application 層はこの抽象だけに依存する。
///
/// 条件は `TRANSPORT_WIFI` かつ `NET_CAPABILITY_VALIDATED` かつ `NOT_METERED`。
/// ポータルに吸われた Wi-Fi や、テザリング経由の回線は通さない。
abstract class NetworkGate {
  /// いま送ってよいか。起動直後など、まだ確認していなければ false。
  bool get isWifiAvailable;

  /// 判定が変わったときの通知。
  ///
  /// 復帰（false → true）はデバウンスして 1 回だけ流す。実装側の責任。
  Stream<bool> get changes;

  /// 現在値を確認し、監視を始める。何度呼んでもよい。
  Future<void> start();

  /// 監視を止める。
  Future<void> dispose();
}
