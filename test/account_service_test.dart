import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/account_api.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

class _MemoryTokenStore implements TokenStore {
  final Map<String, String> values = {};

  @override
  Future<void> write(String ref, String token) async => values[ref] = token;

  @override
  Future<String?> read(String ref) async => values[ref];

  @override
  Future<void> delete(String ref) async => values.remove(ref);
}

/// `check` と `i` だけを返す最小の Misskey。
class _MisskeyStub {
  late HttpServer _server;
  bool approved = false;
  String token = 'token-1';
  String userId = 'user-1';
  String username = 'nana';
  String? name = 'なな';

  final List<String> checkedPaths = [];
  final List<String> seenTokens = [];

  Uri get base => Uri.parse('http://127.0.0.1:${_server.port}');

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handle);
  }

  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    final path = request.uri.path;
    request.response.headers.contentType = ContentType.json;

    if (path.startsWith('/api/miauth/') && path.endsWith('/check')) {
      checkedPaths.add(path);
      request.response.write(
        jsonEncode(
          approved
              ? {
                  'ok': true,
                  'token': token,
                  'user': {'id': userId, 'username': username},
                }
              : {'ok': false},
        ),
      );
      await request.response.close();
      return;
    }

    if (path == '/api/i') {
      final data = jsonDecode(body) as Map<String, dynamic>;
      seenTokens.add(data['i'] as String);
      request.response.write(
        jsonEncode({
          'id': userId,
          'username': username,
          'name': name,
          'avatarUrl': 'https://example.com/avatar.png',
        }),
      );
      await request.response.close();
      return;
    }

    request.response.statusCode = 404;
    request.response.write(jsonEncode({'error': 'not found'}));
    await request.response.close();
  }
}

void main() {
  late _MisskeyStub stub;
  late AppDatabase db;
  late _MemoryTokenStore tokens;
  late AccountService service;

  setUp(() async {
    stub = _MisskeyStub();
    await stub.start();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tokens = _MemoryTokenStore();
    service = AccountService(
      db: db,
      tokens: tokens,
      miAuth: MiAuthClient(dio: defaultDio()),
      accountApi: MisskeyAccountApi(dio: defaultDio()),
    );
  });

  tearDown(() async {
    await stub.close();
    await db.close();
  });

  test('承認前は MiAuthPendingException で、何も保存されない', () async {
    await expectLater(
      service.addViaMiAuth(base: stub.base, session: 'session-1'),
      throwsA(isA<MiAuthPendingException>()),
    );
    expect(await service.accounts(), isEmpty);
    expect(tokens.values, isEmpty);
    expect(stub.checkedPaths, ['/api/miauth/session-1/check']);
  });

  test('承認後はトークンで i を叩き、2 つ目のアカウントも追加できる', () async {
    stub.approved = true;

    final first = await service.addViaMiAuth(
      base: stub.base,
      session: 'session-1',
    );
    expect(first.username, 'nana');
    expect(first.displayName, 'なな');
    expect(first.host, '127.0.0.1:${stub.base.port}');
    expect(first.isPrimary, isTrue);
    expect(stub.seenTokens, ['token-1']);
    expect(tokens.values[first.tokenRef], 'token-1');

    stub
      ..token = 'token-2'
      ..userId = 'user-2'
      ..username = 'kaze';
    final second = await service.addViaMiAuth(
      base: stub.base,
      session: 'session-2',
    );

    expect(second.isPrimary, isFalse);
    expect(tokens.values[second.tokenRef], 'token-2');
    expect((await service.accounts()).map((a) => a.userId), [
      'user-1',
      'user-2',
    ]);
  });

  test('削除でトークンも消え、残った側が primary になる', () async {
    stub.approved = true;
    final first = await service.addViaMiAuth(
      base: stub.base,
      session: 'session-1',
    );
    stub
      ..token = 'token-2'
      ..userId = 'user-2'
      ..username = 'kaze';
    final second = await service.addViaMiAuth(
      base: stub.base,
      session: 'session-2',
    );

    await service.remove(first.id);

    expect(tokens.values.containsKey(first.tokenRef), isFalse);
    final rest = await service.accounts();
    expect(rest.single.id, second.id);
    expect(rest.single.isPrimary, isTrue);
  });
}
