import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/domain/backoff.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/domain/network_gate.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/media/image_compressor.dart';
import 'package:stowstacksend/infrastructure/misskey/drive_api.dart';
import 'package:stowstacksend/infrastructure/misskey/note_api.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// 送信キューの進行（design §3.2〜§3.5, §11.3）。
///
/// 前提は [NetworkGate] が true のときだけ。回線が細いときは何もせず、
/// 復帰の通知で [drain] を 1 回流す。
///
/// 1 件ずつ、`updatedAt` の古い順に送る。前の送信から [sendInterval] 以上
/// あける（連投でレート制限に当たらないため）。
///
/// 写真は書きかけでは上げない。送信確定時（[enqueue] からの [drain]）にだけ
/// `drive/files/create` を呼び、得た ID を即座に DB へ書き戻してから
/// `notes/create` に渡す（design §3.4）。
class SyncOrchestrator extends ChangeNotifier {
  SyncOrchestrator({
    required DraftService drafts,
    required AccountService accounts,
    required NetworkGate gate,
    TokenStore? tokens,
    NoteCreateApi? api,
    DriveFileApi? fileApi,
    ImageCompressor? compressor,
    bool allowInsecureLocal = false,
    Duration sendInterval = const Duration(seconds: 1),
    Future<void> Function(Duration)? sleep,
    DateTime Function()? now,
    Random? random,
  }) {
    _drafts = drafts;
    _accounts = accounts;
    _gate = gate;
    _tokens = tokens ?? accounts.tokens;
    _api = api ?? MisskeyNoteApi();
    _fileApi = fileApi ?? MisskeyDriveApi();
    _compressor = compressor ?? const FlutterImageCompressor();
    _allowInsecureLocal = allowInsecureLocal;
    _sendInterval = sendInterval;
    _sleep = sleep ?? ((d) => Future<void>.delayed(d));
    _now = now ?? DateTime.now;
    _random = random;
  }

  late final DraftService _drafts;
  late final AccountService _accounts;
  late final NetworkGate _gate;
  late final TokenStore _tokens;
  late final NoteCreateApi _api;
  late final DriveFileApi _fileApi;
  late final ImageCompressor _compressor;
  late final bool _allowInsecureLocal;
  late final Duration _sendInterval;
  late final Future<void> Function(Duration) _sleep;
  late final DateTime Function() _now;
  late final Random? _random;

  StreamSubscription<bool>? _gateSubscription;
  Future<void>? _drainFuture;
  bool _pendingDrain = false;
  bool _started = false;
  bool _disposed = false;

  /// いま送ってよい回線か。
  bool get wifiAvailable => _gate.isWifiAvailable;

  /// 送信中の束があるか。
  bool get running => _drainFuture != null;

  /// 現在値を確認し、回線の復帰を待ち受ける。起動時に 1 回呼ぶ。
  ///
  /// 送信途中で落ちた行を `queued` に戻すのもここ（design §3.2）。
  Future<void> start() async {
    if (_started) {
      return;
    }
    _started = true;
    await _drafts.recoverInterrupted();
    _gateSubscription = _gate.changes.listen((available) {
      _notify();
      if (available) {
        unawaited(drain());
      }
    });
    await _gate.start();
    _notify();
    if (_gate.isWifiAvailable) {
      unawaited(drain());
    }
  }

  /// 送信指示。Wi-Fi が無ければ `queued` のまま待つ。
  ///
  /// 送信済み・送信中は受け付けない（design §3.2「編集できるのは local /
  /// queued / failed」）。
  Future<void> enqueue(String draftId) async {
    final draft = await _drafts.find(draftId);
    if (draft == null) {
      return;
    }
    final state = DraftState.fromWire(draft.state);
    if (state == DraftState.sent || state == DraftState.sending) {
      return;
    }
    await _drafts.markQueued(
      draftId,
      // 失敗・再認証待ちからの再試行は、試行回数を 0 に戻して数え直す。
      resetAttempts: state == DraftState.failed || state == DraftState.blocked,
    );
    _notify();
    if (_gate.isWifiAvailable) {
      unawaited(drain());
    }
  }

  /// キューを 1 巡流す。すでに流れていれば、その束の完了を待つ。
  ///
  /// 送信中に別の送信指示が入っても取りこぼさないよう、合図を立てて
  /// 走っている束のあとにもう 1 巡させる。
  Future<void> drain() {
    _pendingDrain = true;
    final running = _drainFuture;
    if (running != null) {
      return running;
    }
    final future = _drainLoop();
    _drainFuture = future;
    return future;
  }

  Future<void> _drainLoop() async {
    try {
      while (_pendingDrain) {
        _pendingDrain = false;
        await _runDrain();
      }
    } finally {
      _drainFuture = null;
    }
    if (_pendingDrain) {
      unawaited(drain());
    }
  }

  Future<void> _runDrain() async {
    _notify();
    var attempted = 0;
    while (_gate.isWifiAvailable) {
      final draft = await _next();
      if (draft == null) {
        break;
      }
      if (attempted > 0) {
        await _sleep(_sendInterval);
      }
      if (!_gate.isWifiAvailable) {
        break;
      }
      await _attempt(draft);
      attempted++;
    }
    _notify();
  }

  Future<DraftRow?> _next() async {
    final blocked = await _drafts.blockedAccountIds();
    return _drafts.nextQueued(
      now: _now().millisecondsSinceEpoch,
      excludedAccountIds: blocked,
    );
  }

  Future<void> _attempt(DraftRow draft) async {
    final account = await _accounts.find(draft.accountId);
    if (account == null) {
      await _drafts.markFailed(
        draft.id,
        attemptCount: draft.attemptCount + 1,
        errorCode: 'NO_ACCOUNT',
        errorMessage: 'アカウントが見つかりません',
      );
      _notify();
      return;
    }

    final token = await _tokens.read(account.tokenRef);
    if (token == null || token.isEmpty) {
      await _drafts.markBlocked(
        draft.id,
        errorCode: 'NO_TOKEN',
        errorMessage: '再認証が必要です',
      );
      _notify();
      return;
    }

    await _drafts.markSending(
      draft.id,
      now: _now().millisecondsSinceEpoch,
    );
    _notify();

    final base = instanceBaseUri(
      account.host,
      allowInsecureLocal: _allowInsecureLocal,
    );

    try {
      // design §3.4: 未アップロードの画像 → fileId の書き戻し → notes/create。
      final fileIds = await _uploadPendingMedia(draft, base: base, token: token);
      final noteId = await _api.createNote(
        base: base,
        token: token,
        text: draft.body,
        cw: draft.cw,
        visibility: draft.visibility,
        localOnly: draft.localOnly,
        replyId: draft.replyId,
        renoteId: draft.renoteId,
        fileIds: fileIds,
      );
      await _drafts.markSent(
        draft.id,
        noteId: noteId,
        sentAt: _now().millisecondsSinceEpoch,
      );
    } on SendFailure catch (e) {
      await _handleFailure(draft, e);
    } on MediaCompressionException catch (e) {
      // 画像が消えた・読めない。送り直しても直らないので諦める。
      await _drafts.markFailed(
        draft.id,
        attemptCount: draft.attemptCount + 1,
        errorCode: 'MEDIA_COMPRESS',
        errorMessage: e.message,
      );
    } catch (e) {
      // 想定外の例外。応答の有無が分からないので、再試行はしない。
      await _drafts.markFailed(
        draft.id,
        attemptCount: draft.attemptCount + 1,
        errorMessage: e.toString(),
      );
    }
    _notify();
  }

  /// まだ `driveFileId` が無い写真だけを上げ、ノートに付ける ID を順番どおり返す。
  ///
  /// 1 枚成功するたびに `mediaJson` へ書き戻す（design §3.4-2）。途中で
  /// 失敗しても、成功済みの ID は DB に残るので、再試行で上げ直さない
  /// （design §11.3）。
  Future<List<String>> _uploadPendingMedia(
    DraftRow draft, {
    required Uri base,
    required String token,
  }) async {
    final media = DraftMedia.decodeList(draft.mediaJson);
    if (media.isEmpty) {
      return const <String>[];
    }

    final working = <DraftMedia>[...media];
    final fileIds = <String>[];
    for (var i = 0; i < working.length; i++) {
      final item = working[i];
      if (item.isUploaded) {
        fileIds.add(item.driveFileId!);
        continue;
      }
      final compressed = await _compressor.compress(item.localPath);
      final fileId = await _fileApi.uploadFile(
        base: base,
        token: token,
        path: compressed.path,
        mime: compressed.mime,
        isSensitive: item.isSensitive,
        alt: item.alt,
      );
      working[i] = item.copyWith(driveFileId: fileId);
      // 即座に書き戻す。ここで落ちても、上げ直しにならない。
      await _drafts.saveMedia(draft.id, working);
      fileIds.add(fileId);
    }
    return fileIds;
  }

  Future<void> _handleFailure(DraftRow draft, SendFailure e) async {
    // 認証が通らない。アカウントのキューごと止める（design §3.5）。
    if (e.isAuth) {
      await _drafts.markBlocked(
        draft.id,
        errorCode: e.code ?? 'HTTP_${e.statusCode}',
        errorMessage: e.message,
      );
      return;
    }

    final attempts = draft.attemptCount + 1;
    if (!e.isRetryable || attempts >= maxSendAttempts) {
      await _drafts.markFailed(
        draft.id,
        attemptCount: attempts,
        errorCode: e.code ?? (e.statusCode?.toString()),
        errorMessage: e.message,
      );
      return;
    }

    final wait = retryDelay(attempts, random: _random);
    await _drafts.markRetry(
      draft.id,
      attemptCount: attempts,
      nextAttemptAt: _now().add(wait).millisecondsSinceEpoch,
      errorCode: e.code ?? (e.statusCode?.toString()),
      errorMessage: e.message,
    );
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_gateSubscription?.cancel());
    _gateSubscription = null;
    unawaited(_gate.dispose());
    super.dispose();
  }
}
