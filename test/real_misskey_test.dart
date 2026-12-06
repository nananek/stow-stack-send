import 'package:drift/native.dart';
import 'dart:io' show Platform;

import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/account_api.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// 実物の Misskey に対する E2E。
///
/// ホストで立てたインスタンス（tool/misskey-e2e）に対して、
/// MiAuth の check → i → 保存、そして notes/create までを本物のサーバーで通す。
/// 管理者トークンが無いときは skip する（通常の `flutter test` では動かない）。
///
///   bash tool/misskey-e2e/start.sh
///   `flutter test test/real_misskey_test.dart --dart-define=MISSKEY_HOST=... --dart-define=MISSKEY_ADMIN_TOKEN=...`
const _host = String.fromEnvironment(
  'MISSKEY_HOST',
  defaultValue: 'http://127.0.0.1:3000',
);
const _adminToken = String.fromEnvironment('MISSKEY_ADMIN_TOKEN');

/// CI では token が無ければ skip ではなく失敗させる（E2E が黙って通るのを防ぐ）。
final Object _skip = (_adminToken.isEmpty && !Platform.environment.containsKey('CI'))
    ? 'MISSKEY_ADMIN_TOKEN 未設定'
    : false;

class _MemoryTokenStore implements TokenStore {
  final Map<String, String> values = {};

  @override
  Future<void> write(String ref, String token) async => values[ref] = token;

  @override
  Future<String?> read(String ref) async => values[ref];

  @override
  Future<void> delete(String ref) async => values.remove(ref);
}

void main() {
  test(
    'MiAuth で認証し、本物の notes/create で送れる',
    () async {
      final base = Uri.parse(_host);
      final dio = defaultDio();
      final miAuth = MiAuthClient(dio: dio);

      // ブラウザの「許可」に相当する操作を、管理者トークンで代行する。
      final session = miAuth.newSession();
      final approve = await dio.postUri<Map<String, dynamic>>(
        apiUri(base, ['api', 'miauth', 'gen-token']),
        data: {
          'i': _adminToken,
          'session': session,
          'name': 'Stow Stack Send',
          'permission': MiAuthClient.scopes,
        },
      );
      expect(approve.data?['token'], isNotNull);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final tokens = _MemoryTokenStore();
      final service = AccountService(
        db: db,
        tokens: tokens,
        miAuth: miAuth,
        accountApi: MisskeyAccountApi(dio: dio),
      );

      final account = await service.addViaMiAuth(base: base, session: session);
      expect(account.host, base.authority);
      expect(account.username, isNotEmpty);
      expect(tokens.values[account.tokenRef], isNotEmpty);

      final token = tokens.values[account.tokenRef]!;
      final note = await dio.postUri<Map<String, dynamic>>(
        apiUri(base, ['api', 'notes', 'create']),
        data: {
          'i': token,
          'text': 'stow-stack-send e2e ${DateTime.now().toIso8601String()}',
          'visibility': 'public',
        },
      );
      final created = note.data?['createdNote'] as Map<String, dynamic>?;
      expect(created?['id'], isA<String>());
      expect(created?['text'], startsWith('stow-stack-send e2e'));

      await db.close();
    },
    skip: _skip,
  );

  test(
    '未承認のセッションは pending のまま',
    () async {
      final base = Uri.parse(_host);
      final miAuth = MiAuthClient(dio: defaultDio());
      final session = miAuth.newSession();

      expect(await miAuth.check(base, session), isNull);
    },
    skip: _skip,
  );
}
