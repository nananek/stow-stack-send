import 'dart:async';

import 'package:flutter/services.dart';
import 'package:stowstacksend/domain/network_gate.dart';

/// Android の `ConnectivityManager` を EventChannel 越しに見る実装。
///
/// 条件（design §3.3 / §11.2）は Kotlin 側で判定する:
/// `TRANSPORT_WIFI` かつ `NET_CAPABILITY_VALIDATED` かつ `NOT_METERED`。
///
/// 復帰（false → true）は 5 秒デバウンスして 1 回だけ流す。`VALIDATED` が
/// 付いた直後に落ちる回線（ポータル・弱い AP）で、送信を始めたり止めたりを
/// 繰り返さないため。
class WifiNetworkGate implements NetworkGate {
  WifiNetworkGate({
    Duration debounce = const Duration(seconds: 5),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _debounce = debounce;
  }

  static const methodChannelName = 'work.chromoly.stowstacksend/network';
  static const eventChannelName = 'work.chromoly.stowstacksend/network_events';

  late final Duration _debounce;
  final DateTime Function() _now;

  final _controller = StreamController<bool>.broadcast();
  StreamSubscription<dynamic>? _subscription;
  MethodChannel? _method;
  EventChannel? _events;

  bool _available = false;
  DateTime? _lastEmitAt;
  bool _started = false;

  @override
  bool get isWifiAvailable => _available;

  @override
  Stream<bool> get changes => _controller.stream;

  @override
  Future<void> start() async {
    if (_started) {
      return;
    }
    _started = true;
    _method ??= const MethodChannel(methodChannelName);
    _events ??= const EventChannel(eventChannelName);

    await refresh();
    _subscription ??= _events!.receiveBroadcastStream().listen(
      _onPlatformEvent,
      onError: (Object _) {},
    );
  }

  /// 起動時と、復帰したと疑わしいときに現在値を引き直す。
  Future<void> refresh() async {
    _method ??= const MethodChannel(methodChannelName);
    bool value;
    try {
      value = await _method!.invokeMethod<bool>('isWifiAvailable') ?? false;
    } on MissingPluginException {
      // テスト用のホストや、Kotlin 側が居ない環境では「使えない」に倒す。
      value = false;
    } on PlatformException {
      value = false;
    }
    _set(value);
  }

  void _onPlatformEvent(dynamic event) {
    if (event is bool) {
      _set(event);
    }
  }

  void _set(bool value) {
    final previous = _available;
    _available = value;
    if (previous == value) {
      return;
    }
    if (value) {
      final last = _lastEmitAt;
      // 直前の復帰から 5 秒以内の再復帰は握りつぶす（デバウンス）。
      if (last != null && _now().difference(last) < _debounce) {
        return;
      }
      _lastEmitAt = _now();
    }
    if (!_controller.isClosed) {
      _controller.add(value);
    }
  }

  @override
  Future<void> dispose() async {
    _started = false;
    await _subscription?.cancel();
    _subscription = null;
    await _controller.close();
  }
}
