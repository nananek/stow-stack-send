import 'package:flutter/foundation.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

class AccountsController extends ChangeNotifier {
  AccountsController(this._service);

  final AccountService _service;

  AccountService get service => _service;

  List<AccountRow> _accounts = const [];
  bool _loading = true;
  String? _error;

  List<AccountRow> get accounts => _accounts;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _accounts = await _service.accounts();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    await _service.remove(id);
    await load();
  }
}
