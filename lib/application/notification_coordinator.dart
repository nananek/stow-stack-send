import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stowstacksend/application/note_probe.dart';
import 'package:stowstacksend/application/notification_presenter.dart';
import 'package:stowstacksend/application/notification_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

/// 通知の取得と提示の順番を回す小さなコーディネータ（design §6.1 / §11.2）。
///
/// 起動時に 1 回、Wi-Fi が使えるようになったときに 1 回。取得は Wi-Fi が
/// あるときだけ行い、提示はオフラインでも保存済みのぶんで行う。15 分の
/// 定期実行（WorkManager）はまだ入れない。
class NotificationCoordinator {
  NotificationCoordinator({
    required this.db,
    required this.notifications,
    required this.presenter,
    this.probe,
    this.sync,
    this.wifiAvailable,
  });

  final AppDatabase db;
  final NotificationFetcher notifications;
  final NotificationPresenter presenter;

  /// 後追いプローブ（design §7.1）。取得の後、提示の前に 1 回走らせる。
  final NoteProber? probe;

  final Listenable? sync;
  final bool Function()? wifiAvailable;

  bool _started = false;
  bool _lastWifi = false;
  bool _pending = false;
  Future<void>? _running;

  /// 起動時の 1 回と、回線の復帰の待ち受けを始める。
  void start() {
    if (_started) {
      return;
    }
    _started = true;
    _lastWifi = wifiAvailable?.call() ?? false;
    sync?.addListener(_onSyncChanged);
    unawaited(runOnce());
  }

  /// 取得（Wi-Fi があるときだけ）と提示を 1 巡する。
  ///
  /// すでに走っていれば、その束の後にもう 1 巡させる。取得の失敗は
  /// アカウント単位で握りつぶし、保存済みのぶんの提示は続ける。
  Future<void> runOnce() {
    _pending = true;
    final running = _running;
    if (running != null) {
      return running;
    }
    final future = _loop();
    _running = future;
    return future;
  }

  Future<void> _loop() async {
    try {
      while (_pending) {
        _pending = false;
        final wifi = wifiAvailable?.call() ?? false;
        if (wifi) {
          final accounts = await db.select(db.accounts).get();
          for (final account in accounts) {
            try {
              await notifications.fetch(account);
            } catch (_) {
              // 1 アカウントの失敗で他のアカウントを止めない。次の機会に
              // カーソルから取り直す。
            }
            try {
              // 取得したぶんに対して 1 回だけ探す。成功したノートは
              // probedAt が立ち、次回以降は走らない（design §7.1）。
              await probe?.run(account);
            } catch (_) {
              // プローブの失敗で提示と送信キューを止めない。5xx・通信断は
              // probedAt を立てていないので、次の Wi-Fi でやり直せる。
            }
          }
        }
        try {
          await presenter.present(allowNetwork: wifi);
        } catch (_) {
          // 提示の失敗で送信キューやアプリを止めない。
        }
      }
    } finally {
      _running = null;
    }
  }

  void _onSyncChanged() {
    final wifi = wifiAvailable?.call() ?? false;
    final becameAvailable = wifi && !_lastWifi;
    _lastWifi = wifi;
    if (becameAvailable) {
      unawaited(runOnce());
    }
  }

  void dispose() {
    sync?.removeListener(_onSyncChanged);
  }
}
