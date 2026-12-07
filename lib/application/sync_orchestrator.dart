import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/reaction_service.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/domain/backoff.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/domain/network_gate.dart';
import 'package:stowstacksend/domain/pending_reaction.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/media/image_compressor.dart';
import 'package:stowstacksend/infrastructure/misskey/drive_api.dart';
import 'package:stowstacksend/infrastructure/misskey/note_api.dart';
import 'package:stowstacksend/infrastructure/misskey/reaction_api.dart';
import 'package:stowstacksend/infrastructure/notify/local_notifier.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// 送信キューの進行（design §3.2〜§3.5, §11.3）。
///
/// 前提は [NetworkGate] が true のときだけ。回線が細いときは何もせず、
/// 復帰の通知で [drain] を 1 回流す。
///
/// 1 件ずつ、`updatedAt` の古い順に送る。前の送信から [sendInterval] 以上
/// あける（連投でレート制限に当たらないため）。
///
/// 下書きを先に片づけ、そのあとリアクションを流す（design §8.2）。
/// リアクションは `lastPostedAt` を触らない（design §8.3）。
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
    ReactionService? reactions,
    ReactionApi? reactionApi,
    LocalNotifier? notifier,
    SettingsService? settings,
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
    _reactions = reactions ?? ReactionService(db: drafts.db);
    _reactionApi = reactionApi ?? MisskeyReactionApi();
    _notifier = notifier;
    _settings = settings;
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
  late final ReactionService _reactions;
  late final ReactionApi _reactionApi;
  LocalNotifier? _notifier;
  SettingsService? _settings;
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

  /// リアクションのキュー。ピッカー UI はここから待ち件数と状態を読む。
  ReactionService get reactionService => _reactions;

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
    // design §8.2: リアクションも送信中で落ちた行を戻す。
    await _reactions.recoverInterrupted();
    // design §3.2: 送信済みは 30 日で消す。
    await _drafts.deleteSentBefore(
      _now().subtract(const Duration(days: 30)).millisecondsSinceEpoch,
    );
    // リアクションの送信済み・取り消しも同じだけ残す。
    await _reactions.deleteFinishedBefore(
      _now().subtract(const Duration(days: 30)).millisecondsSinceEpoch,
    );
    _gateSubscription = _gate.changes.listen((available) {
      _notify();
      if (available) {
        unawaited(_updateDraftStack());
        unawaited(drain());
      }
    });
    await _gate.start();
    _notify();
    if (_gate.isWifiAvailable) {
      unawaited(_updateDraftStack());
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

  /// リアクションの送信指示（design §8.2）。
  ///
  /// 同じノートへの指示は 1 行に畳まれる。Wi-Fi が無ければ `queued` のまま待つ。
  Future<PendingReactionRow> enqueueReaction({
    required String accountId,
    required String noteId,
    required ReactionOperation operation,
    String? reaction,
  }) async {
    final row = await _reactions.enqueue(
      accountId: accountId,
      noteId: noteId,
      operation: operation,
      reaction: reaction,
    );
    _notify();
    if (_gate.isWifiAvailable) {
      unawaited(drain());
    }
    return row;
  }

  /// 失敗・再認証待ちのリアクションをやり直す。
  Future<void> retryReaction(String id) async {
    await _reactions.markQueued(id, resetAttempts: true);
    _notify();
    if (_gate.isWifiAvailable) {
      unawaited(drain());
    }
  }

  /// 取り消す。送信前なら送らない。
  Future<void> cancelReaction(String id) async {
    await _reactions.cancel(id);
    _notify();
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
    var attempted = false;
    while (_gate.isWifiAvailable) {
      final draft = await _next();
      if (draft == null) {
        break;
      }
      if (attempted) {
        await _sleep(_sendInterval);
      }
      if (!_gate.isWifiAvailable) {
        break;
      }
      await _attempt(draft);
      attempted = true;
    }

    // 下書きのあとにリアクション（design §8.2）。間隔は下書きと同じく
    // [sendInterval]。直前が下書きでも 1 秒あける。
    while (_gate.isWifiAvailable) {
      final reaction = await _nextReaction();
      if (reaction == null) {
        break;
      }
      if (attempted) {
        await _sleep(_sendInterval);
      }
      if (!_gate.isWifiAvailable) {
        break;
      }
      await _attemptReaction(reaction);
      attempted = true;
    }
    _notify();
  }

  /// 下書き・リアクションのどちらかで止めているアカウント。
  Future<Set<String>> _blockedAccounts() async {
    final drafts = await _drafts.blockedAccountIds();
    final reactions = await _reactions.blockedAccountIds();
    return <String>{...drafts, ...reactions};
  }

  Future<DraftRow?> _next() async {
    final blocked = await _blockedAccounts();
    return _drafts.nextQueued(
      now: _now().millisecondsSinceEpoch,
      excludedAccountIds: blocked,
    );
  }

  Future<PendingReactionRow?> _nextReaction() async {
    final blocked = await _blockedAccounts();
    return _reactions.nextQueued(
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
      final sentAt = _now().millisecondsSinceEpoch;
      await _drafts.markSent(
        draft.id,
        noteId: noteId,
        sentAt: sentAt,
      );
      // リアクション通知のクールタイムの起点（design §6.2）。
      await _accounts.markPosted(draft.accountId, at: sentAt);
      // 送った分だけ「下書き N 件」を減らす（0 なら取り下げる）。
      await _updateDraftStack();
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

  /// リアクション 1 件を送る（design §8.2）。
  ///
  /// 成功しても通知しない。`lastPostedAt` も通知カーソルも触らない（§8.3）。
  Future<void> _attemptReaction(PendingReactionRow row) async {
    final account = await _accounts.find(row.accountId);
    if (account == null) {
      await _reactions.markFailed(
        row.id,
        attemptCount: row.attemptCount + 1,
        errorCode: 'NO_ACCOUNT',
        errorMessage: 'アカウントが見つかりません',
      );
      _notify();
      return;
    }

    final token = await _tokens.read(account.tokenRef);
    if (token == null || token.isEmpty) {
      await _reactions.markBlocked(
        row.id,
        errorCode: 'NO_TOKEN',
        errorMessage: '再認証が必要です',
      );
      _notify();
      return;
    }

    final operation = ReactionOperation.fromWire(row.operation);
    final reaction = row.reaction;
    if (operation.requiresReaction && (reaction == null || reaction.isEmpty)) {
      await _reactions.markFailed(
        row.id,
        attemptCount: row.attemptCount + 1,
        errorCode: 'NO_REACTION',
        errorMessage: 'リアクションがありません',
      );
      _notify();
      return;
    }

    await _reactions.markSending(row.id, now: _now().millisecondsSinceEpoch);
    _notify();

    final base = instanceBaseUri(
      account.host,
      allowInsecureLocal: _allowInsecureLocal,
    );

    try {
      switch (operation) {
        case ReactionOperation.add:
          await _reactionApi.create(
            base: base,
            token: token,
            noteId: row.noteId,
            reaction: reaction!,
          );
          break;
        case ReactionOperation.remove:
          await _reactionApi.delete(
            base: base,
            token: token,
            noteId: row.noteId,
          );
          break;
        case ReactionOperation.replace:
          // delete の `NOT_REACTED` は API 側で成功扱い。delete が通っても
          // create が失敗したら operation は replace のまま再試行する（§8.2）。
          await _reactionApi.delete(
            base: base,
            token: token,
            noteId: row.noteId,
          );
          await _reactionApi.create(
            base: base,
            token: token,
            noteId: row.noteId,
            reaction: reaction!,
          );
          break;
      }
      await _reactions.markSent(row.id, sentAt: _now().millisecondsSinceEpoch);
      // リアクションの成功では lastPostedAt も通知カーソルも進めない（§8.3）。
    } on ReactionFailure catch (e) {
      await _handleReactionFailure(row, e);
    } catch (e) {
      // 想定外の例外。応答の有無が分からないので、再試行はしない。
      await _reactions.markFailed(
        row.id,
        attemptCount: row.attemptCount + 1,
        errorMessage: e.toString(),
      );
    }
    _notify();
  }

  Future<void> _handleReactionFailure(
    PendingReactionRow row,
    ReactionFailure e,
  ) async {
    // 認証が通らない。アカウントのキューごと止める（design §8.2）。
    if (e.isAuth) {
      await _reactions.markBlocked(
        row.id,
        errorCode: e.code ?? 'HTTP_${e.statusCode}',
        errorMessage: e.message,
      );
      return;
    }

    final attempts = row.attemptCount + 1;
    if (!e.isRetryable || attempts >= maxSendAttempts) {
      await _reactions.markFailed(
        row.id,
        attemptCount: attempts,
        errorCode: e.code ?? (e.statusCode?.toString()),
        errorMessage: e.message,
      );
      await _notifyReactionFailure(row, e.message);
      return;
    }

    final wait = retryDelay(attempts, random: _random);
    await _reactions.markRetry(
      row.id,
      attemptCount: attempts,
      nextAttemptAt: _now().add(wait).millisecondsSinceEpoch,
      errorCode: e.code ?? (e.statusCode?.toString()),
      errorMessage: e.message,
    );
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
      await _notifySendFailure(draft, e.message);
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

  /// Wi-Fi が戻ったときの「下書き N 件（送信待ち M）」（design §6.1）。
  ///
  /// アカウント別に行を並べる。0 件なら取り下げる。
  Future<void> _updateDraftStack() async {
    final notifier = _notifier;
    if (notifier == null) {
      return;
    }
    if (!(await _settings?.draftStackEnabled() ?? true)) {
      await notifier.cancel(NotificationIds.draftStack);
      return;
    }
    final accounts = await _accounts.accounts();
    var total = 0;
    var queued = 0;
    final lines = <String>[];
    for (final account in accounts) {
      final count = await _drafts.countPending(account.id);
      final waiting = await _drafts.countQueued(account.id);
      if (count == 0) {
        continue;
      }
      total += count;
      queued += waiting;
      final suffix = waiting == 0 ? '$count 件' : '$count 件（送信待ち $waiting）';
      lines.add('@${account.username}@${account.host}: $suffix');
    }

    if (total == 0) {
      await notifier.cancel(NotificationIds.draftStack);
      return;
    }
    await notifier.show(
      LocalNotification(
        id: NotificationIds.draftStack,
        channel: LocalNotificationChannel.stow,
        title: '下書き $total 件（送信待ち $queued）',
        body: 'Wi-Fi が戻ったら送ります',
        lines: lines,
        onlyAlertOnce: true,
      ),
    );
  }

  /// 5 回失敗したときの 1 通（design §6.1「同期失敗」）。
  Future<void> _notifySendFailure(DraftRow draft, String reason) async {
    final notifier = _notifier;
    if (notifier == null) {
      return;
    }
    if (!(await _settings?.draftStackEnabled() ?? true)) {
      return;
    }
    final head = draft.body.trim();
    final excerpt = head.length <= 24 ? head : '${head.substring(0, 24)}…';
    await notifier.show(
      LocalNotification(
        id: NotificationIds.syncFailure,
        channel: LocalNotificationChannel.stow,
        title: '送信できませんでした',
        body: excerpt.isEmpty ? reason : '$excerpt ・ $reason',
        onlyAlertOnce: false,
      ),
    );
  }

  /// 恒久失敗（5 回失敗・直らないエラー）の 1 通（design §6.1「同期失敗」）。
  Future<void> _notifyReactionFailure(
    PendingReactionRow row,
    String reason,
  ) async {
    final notifier = _notifier;
    if (notifier == null) {
      return;
    }
    if (!(await _settings?.draftStackEnabled() ?? true)) {
      return;
    }
    await notifier.show(
      LocalNotification(
        id: NotificationIds.syncFailure,
        channel: LocalNotificationChannel.stow,
        title: 'リアクションできませんでした',
        body: 'ノート ${row.noteId} ・ $reason',
        onlyAlertOnce: false,
      ),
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
