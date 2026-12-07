import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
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
  }) : settingsService = settings {
    _sync = sync;
    _sync?.addListener(_onSyncChanged);
  }

  final AccountService _accounts;
  final DraftService _drafts;
  final SettingsService? settingsService;
  late final SyncOrchestrator? _sync;

  List<AccountRow> _all = const [];
  AccountRow? _current;
  List<DraftRow> _draftsForCurrent = const [];
  bool _loading = true;
  String? _error;
  DraftVisibility _defaultVisibility = DraftVisibility.public;
  bool _defaultLocalOnly = false;
  bool _refreshing = false;
  bool _refreshAgain = false;

  List<AccountRow> get accounts => _all;
  AccountRow? get current => _current;
  List<DraftRow> get drafts => _draftsForCurrent;
  bool get loading => _loading;
  String? get error => _error;

  /// 下書きの件数（バナー用）。
  int get draftCount => _draftsForCurrent.length;

  /// 送信待ちの件数（バナー用）。
  int get queuedCount => _draftsForCurrent
      .where((d) => d.state == DraftState.queued.wire)
      .length;

  bool get wifiAvailable => _sync?.wifiAvailable ?? false;

  /// 新しい下書きの初期値（設定画面で変える）。
  DraftVisibility get defaultVisibility => _defaultVisibility;
  bool get defaultLocalOnly => _defaultLocalOnly;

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
      _all = await _accounts.accounts();
      if (_all.isEmpty) {
        _current = null;
        _draftsForCurrent = const [];
      } else {
        _current = _all.firstWhere(
          (a) => a.isPrimary,
          orElse: () => _all.first,
        );
        _draftsForCurrent = await _drafts.listFor(_current!.id);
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
      } while (_refreshAgain);
    } finally {
      _refreshing = false;
    }
    notifyListeners();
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
