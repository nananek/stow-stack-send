package work.chromoly.stowstacksend

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Wi-Fi ゲート (design §3.3 / §11.2)。
 *
 * `INTERNET` を持ち、`TRANSPORT_WIFI` か `TRANSPORT_ETHERNET` のとき true。
 *
 * `VALIDATED` と `NOT_METERED` は見ない。F-Droid の `NetworkMonitor` も
 * 「オンライン」を `NET_CAPABILITY_INTERNET` だけで判断し、従量制は警告に
 * とどめている。`VALIDATED` はポータル・VPN・到達性チェックが通らない網で
 * false のまま、`NOT_METERED` は端末側で「従量制」に倒れている Wi-Fi で
 * false になり、どちらも「Wi-Fi に居るのに送れない」状態を作る。
 *
 * 現在値は `activeNetwork` を引き直すと null のことがある（F-Droid も
 * 同じ理由でコールバックの capabilities を使う）。直近の
 * `onCapabilitiesChanged` を覚えておき、引けなければそちらを使う。
 * 判定はここに閉じ込め、Dart 側は NetworkGate 越しに bool だけを見る。
 *
 * - 現在値: MethodChannel `isWifiAvailable`
 * - 変化: EventChannel で bool を流す（同じ値は流さない）
 *
 * 復帰のデバウンス (5 秒) は Dart 側で行う。判定の生の変化はそのまま流す。
 */
class MainActivity : FlutterActivity() {
    private companion object {
        const val METHOD_CHANNEL = "work.chromoly.stowstacksend/network"
        const val EVENT_CHANNEL = "work.chromoly.stowstacksend/network_events"
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventSink: EventChannel.EventSink? = null
    private var networkCallback: ConnectivityManager.NetworkCallback? = null
    private var lastValue: Boolean? = null
    private var latestCapabilities: NetworkCapabilities? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val manager =
            getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isWifiAvailable" ->
                        result.success(isWifiAvailable(currentCapabilities(manager)))
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    lastValue = null
                    startWatching(manager)
                    emit(manager, force = true)
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                    stopWatching(manager)
                }
            })
    }

    override fun onDestroy() {
        val manager =
            getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        stopWatching(manager)
        eventSink = null
        super.onDestroy()
    }

    private fun currentCapabilities(manager: ConnectivityManager): NetworkCapabilities? =
        manager.getNetworkCapabilities(manager.activeNetwork) ?: latestCapabilities

    private fun isWifiAvailable(capabilities: NetworkCapabilities?): Boolean {
        if (capabilities == null) {
            return false
        }
        if (!capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)) {
            return false
        }
        return capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) ||
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)
    }

    private fun startWatching(manager: ConnectivityManager) {
        if (networkCallback != null) {
            return
        }
        val callback = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) {
                emit(manager)
            }

            override fun onLost(network: Network) {
                latestCapabilities = null
                emit(manager)
            }

            override fun onCapabilitiesChanged(
                network: Network,
                capabilities: NetworkCapabilities,
            ) {
                latestCapabilities = capabilities
                emit(manager)
            }
        }
        networkCallback = callback
        try {
            manager.registerDefaultNetworkCallback(callback)
        } catch (_: Exception) {
            // 権限が無い・OS が古いなど。ゲートは「使えない」に倒す。
            networkCallback = null
        }
    }

    private fun stopWatching(manager: ConnectivityManager) {
        val callback = networkCallback ?: return
        networkCallback = null
        try {
            manager.unregisterNetworkCallback(callback)
        } catch (_: Exception) {
            // 登録できていなければ何もしない。
        }
    }

    /** コールバックは binder スレッドに来るので、main に移してから流す。 */
    private fun emit(manager: ConnectivityManager, force: Boolean = false) {
        val value = isWifiAvailable(currentCapabilities(manager))
        mainHandler.post {
            val previous = lastValue
            if (!force && value == previous) {
                return@post
            }
            lastValue = value
            eventSink?.success(value)
        }
    }
}
