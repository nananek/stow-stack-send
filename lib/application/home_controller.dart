import 'dart:async';

import 'package:drift/drift.dart' show BooleanExpressionOperators, countAll;
import 'package:flutter/foundation.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/emoji_cache.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

/// ホーム画面（選択中のアカウントの下書き一覧）の状態。
class HomeController extends ChangeNotifier {
  HomeController(
    this._accounts,
    this._drafts, {
    SettingsService? settings,
    SyncOrchestrator? sync,
    EmojiCache? emojis,
  }) : settingsService = settings,
       emojiCache = emojis {
    _sync = sync;
    _sync?.addListener(_onSyncChanged);
  }

  final AccountService _accounts;
  final DraftService _drafts;
  final SettingsService? settingsService;

  /// カスタム絵文字（本文の入力補助と表示に使う）。
  final EmojiCache? emojiCache;
  late final SyncOrchestrator? _sync;

  List<AccountRow> _all = const [];
  AccountRow? _current;
  List<DraftRow> _draftsForCurrent = const [];
  int _reactionCountForCurrent = 0;
  bool _loading = true;
  String? _error;
  DraftVisibility _defaultVisibility = DraftVisibility.public;
  bool _defaultLocalOnly = false;

  /// 通知の設定（design §6.1 / §6.3）。
  bool _reactionsEnabled = true;
  ReactionDisplayPolicy _reactionDisplayPolicy = ReactionDisplayPolicy.mutual;
  bool _draftStackEnabled = true;
  bool _refreshing = false;
  bool _refreshAgain = false;

  /// まだ表示していない通知の件数（ホームのベルのバッジ。design §6.1）。
  int _unreadNotificationCount = 0;

  List<AccountRow> get accounts => _all;
  AccountRow? get current => _current;
  List<DraftRow> get drafts => _draftsForCurrent;
  bool get loading => _loading;
  String? get error => _error;

  /// まだ送っていない下書きの件数（バナー用）。送信済みは数えない。
  int get draftCount =>
      _draftsForCurrent.where((d) => d.state != DraftState.sent.wire).length;

  /// 送信待ちの件数（バナー用）。
  int get queuedCount =>
      _draftsForCurrent.where((d) => d.state == DraftState.queued.wire).length;

  /// まだ送っていないリアクションの件数（バナー用。design §8.2）。
  int get reactionCount => _reactionCountForCurrent;

  bool get wifiAvailable => _sync?.wifiAvailable ?? false;

  /// 新しい下書きの初期値（設定画面で変える）。
  DraftVisibility get defaultVisibility => _defaultVisibility;
  bool get defaultLocalOnly => _defaultLocalOnly;

  /// 「リアクションと返信」の通知（design §6.1）。
  bool get reactionsEnabled => _reactionsEnabled;

  /// リアクションを表示する相手（design §6.3）。
  ReactionDisplayPolicy get reactionDisplayPolicy => _reactionDisplayPolicy;

  /// 下書きスタックの通知（design §6.1）。
  bool get draftStackEnabled => _draftStackEnabled;

  /// ホームのベルに出す未提示の件数（design §6.1）。
  int get unreadNotificationCount => _unreadNotificationCount;

  AccountService get accountService => _accounts;

  Future<void> setDefaultVisibility(DraftVisibility value) async {
    await settingsService?.setDefaultVisibility(value);
    _defaultVisibility = value;
    notifyListeners();
  }

  Future<void> setDefaultLocalOnly({required bool value}) async {
    await settingsService?.setDefaultLocalOnly(value: value);
    _defaultLocalOnly = value;
    notifyListeners();
  }

  Future<void> setReactionsEnabled({required bool value}) async {
    await settingsService?.setReactionsEnabled(value: value);
    _reactionsEnabled = value;
    notifyListeners();
  }

  Future<void> setReactionDisplayPolicy(ReactionDisplayPolicy value) async {
    await settingsService?.setReactionDisplayPolicy(value);
    _reactionDisplayPolicy = value;
    notifyListeners();
  }

  Future<void> setDraftStackEnabled({required bool value}) async {
    await settingsService?.setDraftStackEnabled(value: value);
    _draftStackEnabled = value;
    notifyListeners();
  }

  DraftService get draftService => _drafts;
  SyncOrchestrator? get sync => _sync;

  /// 回線の監視を始める。送信途中で落ちた行の復旧もここで起きる。
  Future<void> startSync() async {
    await _sync?.start();
    await refreshDrafts();
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _defaultVisibility =
          await settingsService?.defaultVisibility() ?? _defaultVisibility;
      _defaultLocalOnly =
          await settingsService?.defaultLocalOnly() ?? _defaultLocalOnly;
      _reactionsEnabled =
          await settingsService?.reactionsEnabled() ?? _reactionsEnabled;
      _reactionDisplayPolicy =
          await settingsService?.reactionDisplayPolicy() ??
          _reactionDisplayPolicy;
      _draftStackEnabled =
          await settingsService?.draftStackEnabled() ?? _draftStackEnabled;
      _all = await _accounts.accounts();
      if (_all.isEmpty) {
        _current = null;
        _draftsForCurrent = const [];
        _reactionCountForCurrent = 0;
        _unreadNotificationCount = 0;
      } else {
        _current = _all.firstWhere(
          (a) => a.isPrimary,
          orElse: () => _all.first,
        );
        _draftsForCurrent = await _drafts.listFor(_current!.id);
        _reactionCountForCurrent = await _countPendingReactions(_current!.id);
        _unreadNotificationCount = await _countUnread(_current!.id);
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 一覧だけ引き直す。状態が変わるたびに呼ばれるので、 spinner は出さない。
  Future<void> refreshDrafts() async {
    final current = _current;
    if (current == null) {
      return;
    }
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    try {
      do {
        _refreshAgain = false;
        _draftsForCurrent = await _drafts.listFor(current.id);
        _reactionCountForCurrent = await _countPendingReactions(current.id);
      } while (_refreshAgain);
    } finally {
      _refreshing = false;
    }
    notifyListeners();
  }

  /// ベルのバッジだけ引き直す。通知一覧から戻ったときに呼ぶ。
  Future<void> refreshNotificationBadge() async {
    final current = _current;
    if (current == null) {
      return;
    }
    _unreadNotificationCount = await _countUnread(current.id);
    notifyListeners();
  }

  /// まだ送っていないリアクションの行数。送信キューが無ければ 0。
  Future<int> _countPendingReactions(String accountId) async {
    final reactions = _sync?.reactionService;
    if (reactions == null) {
      return 0;
    }
    return reactions.countPending(accountId);
  }

  /// まだ表示していない通知の行数（`notifiedAt` が null）。
  Future<int> _countUnread(String accountId) async {
    final db = _accounts.db;
    final count = countAll();
    final query = db.selectOnly(db.notifications)
      ..addColumns([count])
      ..where(
        db.notifications.accountId.equals(accountId) &
            db.notifications.notifiedAt.isNull(),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  void _onSyncChanged() {
    unawaited(refreshDrafts());
  }

  Future<void> selectAccount(String accountId) async {
    await _accounts.setPrimary(accountId);
    await load();
  }

  /// 送信指示。Wi-Fi が無ければ `queued` のまま待つ（design §3.3）。
  Future<void> sendDraft(String id) async {
    await _sync?.enqueue(id);
    await refreshDrafts();
  }

  Future<void> retryDraft(String id) => sendDraft(id);

  Future<DraftRow> saveDraft({
    String? id,
    required String text,
    String? cw,
    DraftVisibility visibility = DraftVisibility.public,
    bool localOnly = false,
    List<DraftMedia>? media,
  }) async {
    final account = _current;
    if (account == null) {
      throw StateError('no account selected');
    }
    final trimmedCw = (cw == null || cw.trim().isEmpty) ? null : cw;
    final DraftRow saved;
    if (id == null) {
      saved = await _drafts.create(
        accountId: account.id,
        text: text,
        cw: trimmedCw,
        visibility: visibility,
        localOnly: localOnly,
        media: media ?? const <DraftMedia>[],
      );
    } else {
      await _drafts.update(
        id,
        text: text,
        cw: trimmedCw,
        visibility: visibility,
        localOnly: localOnly,
        media: media,
      );
      saved = (await _drafts.find(id))!;
    }
    await load();
    return saved;
  }

  /// 返信の下書きを作る（design §8.1）。
  ///
  /// 通知から辿ったノートに返すときの入口。本文は空のまま、宛先だけ入れて
  /// 一覧に積む（送信は通常の下書きと同じキュー）。
  Future<DraftRow> createReplyDraft(String noteId) async {
    final account = _current;
    if (account == null) {
      throw StateError('no account selected');
    }
    final saved = await _drafts.create(
      accountId: account.id,
      replyId: noteId,
      visibility: _defaultVisibility,
      localOnly: _defaultLocalOnly,
    );
    await load();
    return saved;
  }

  Future<void> deleteDraft(String id) async {
    await _drafts.delete(id);
    await load();
  }

  @override
  void dispose() {
    _sync?.removeListener(_onSyncChanged);
    super.dispose();
  }
}
