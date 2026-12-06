import 'package:flutter/foundation.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

/// ホーム画面（選択中のアカウントの下書き一覧）の状態。
class HomeController extends ChangeNotifier {
  HomeController(this._accounts, this._drafts);

  final AccountService _accounts;
  final DraftService _drafts;

  List<AccountRow> _all = const [];
  AccountRow? _current;
  List<DraftRow> _draftsForCurrent = const [];
  bool _loading = true;
  String? _error;

  List<AccountRow> get accounts => _all;
  AccountRow? get current => _current;
  List<DraftRow> get drafts => _draftsForCurrent;
  bool get loading => _loading;
  String? get error => _error;

  AccountService get accountService => _accounts;
  DraftService get draftService => _drafts;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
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

  Future<void> selectAccount(String accountId) async {
    await _accounts.setPrimary(accountId);
    await load();
  }

  Future<DraftRow> saveDraft({
    String? id,
    required String text,
    String? cw,
    DraftVisibility visibility = DraftVisibility.public,
    bool localOnly = false,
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
      );
    } else {
      await _drafts.update(
        id,
        text: text,
        cw: trimmedCw,
        visibility: visibility,
        localOnly: localOnly,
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
}
