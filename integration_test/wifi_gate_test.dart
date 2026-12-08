// Wi-Fi ゲートが端末の接続状態を拾えるかを見る（Kotlin 側の判定込み）。
//
//   flutter test integration_test/wifi_gate_test.dart -d emulator-5558
//
// 期待値は端末のネットワーク次第なので、値は表示だけして
// 「例外なく現在値が取れる」ことを確かめる。

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stowstacksend/infrastructure/network/wifi_network_gate.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Wi-Fi ゲートが現在値を返す', (tester) async {
    final gate = WifiNetworkGate();
    await gate.start();
    // ignore: avoid_print
    print('WIFI_AVAILABLE=${gate.isWifiAvailable}');

    // 変化が来なくても落とさない（回線が動かなければ何も来ない）。
    final first = await gate.changes.first.timeout(
      const Duration(seconds: 3),
      onTimeout: () => gate.isWifiAvailable,
    );
    // ignore: avoid_print
    print('WIFI_FIRST_EVENT=$first');
    expect(first, isA<bool>());
  });
}
