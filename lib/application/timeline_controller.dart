import 'package:flutter/foundation.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/timeline_api.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// 自分のタイムライン。上から新しい順に、下へ辿る。
class TimelineController extends ChangeNotifier {
  TimelineController({
    required this.account,
    required this.tokens,
    TimelineApi? api,
    this.allowInsecureLocal = false,
    this.pageSize = 20,
  }) : _api = api ?? TimelineApi();

  final AccountRow account;
  final TokenStore tokens;
  final bool allowInsecureLocal;
  final TimelineApi _api;

  /// 1 ページの件数。
  final int pageSize;

  final List<TimelineNote> _notes = [];

  List<TimelineNote> get notes => List.unmodifiable(_notes);

  bool _loading = false;
  bool get loading => _loading;

  /// 続きがあるか（最後のページが埋まっていれば true）。
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  String? _error;
  String? get error => _error;

  bool _started = false;

  Future<void> load() async {
    if (_started) {
      return;
    }
    _started = true;
    await refresh();
  }

  Future<void> refresh() async {
    if (_loading) {
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _fetch();
      _notes
        ..clear()
        ..addAll(page);
      _hasMore = page.length >= pageSize;
    } catch (e) {
      _error = 'タイムラインを取れませんでした';
      if (kDebugMode) {
        debugPrint('timeline refresh failed: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_loading || !_hasMore || _notes.isEmpty) {
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      final page = await _fetch(untilId: _notes.last.id);
      _notes.addAll(page);
      _hasMore = page.length >= pageSize;
    } catch (_) {
      _error = '続きを取れませんでした';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<TimelineNote>> _fetch({String? untilId}) async {
    final token = await tokens.read(account.tokenRef);
    if (token == null) {
      throw StateError('token unavailable');
    }
    return _api.userNotes(
      base: instanceBaseUri(
        account.host,
        allowInsecureLocal: allowInsecureLocal,
      ),
      token: token,
      userId: account.userId,
      limit: pageSize,
      untilId: untilId,
    );
  }
}
