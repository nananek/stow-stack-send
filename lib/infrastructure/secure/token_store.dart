import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// アカウントのトークンを Keystore 裏に置く。
///
/// DB にはキー（`tokenRef`）だけを保存する。
abstract class TokenStore {
  Future<void> write(String ref, String token);

  Future<String?> read(String ref);

  Future<void> delete(String ref);
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<void> write(String ref, String token) =>
      _storage.write(key: ref, value: token);

  @override
  Future<String?> read(String ref) => _storage.read(key: ref);

  @override
  Future<void> delete(String ref) => _storage.delete(key: ref);
}
