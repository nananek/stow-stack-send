import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/emoji_cache.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/emoji_api.dart';
import 'package:stowstacksend/presentation/widgets/reaction_emoji.dart';

class _FakeEmojiApi extends EmojiApi {
  _FakeEmojiApi(this.emojis, {this.fail = false}) : super(dio: Dio());

  final Map<String, String> emojis;
  final bool fail;
  int calls = 0;
  String? lastToken;

  @override
  Future<Map<String, String>> fetch(Uri base, {String? token}) async {
    calls++;
    lastToken = token;
    if (fail) {
      throw DioException(requestOptions: RequestOptions(path: '/api/emojis'));
    }
    return emojis;
  }
}

/// host ごとに違う一覧を返す API（リモート絵文字の確認用）。
class _HostedEmojiApi extends EmojiApi {
  _HostedEmojiApi(this.byHost) : super(dio: Dio());

  final Map<String, Map<String, String>> byHost;
  final List<String> asked = [];

  @override
  Future<Map<String, String>> fetch(Uri base, {String? token}) async {
    asked.add(base.host);
    return byHost[base.host] ?? const {};
  }
}

void main() {
  test('リモートのリアクションは、その host の一覧まで引きに行く', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final api = _HostedEmojiApi({
      'a.test': {'local': 'https://a/local.png'},
      'b.test': {'remotey': 'https://b/remotey.png'},
    });
    final cache = EmojiCache(db: db, api: api);

    final map = await cache.resolveForReactions('a.test', [
      ':local:',
      ':remotey@b.test:',
      '👍',
    ]);

    expect(map['local'], 'https://a/local.png');
    expect(map['remotey@b.test'], 'https://b/remotey.png');
    expect(api.asked, ['a.test', 'b.test']);
  });

  test('リモートの絵文字は name@host で引ける', () {
    final parsed = EmojiApi.parseResponse({
      'emojis': [
        {'name': 'blobcat', 'url': 'https://local/blobcat.png'},
        {
          'name': 'blobcat',
          'host': 'remote.test',
          'url': 'https://remote/blobcat.png',
        },
      ],
    });
    expect(parsed['blobcat'], 'https://local/blobcat.png');
    expect(parsed['blobcat@remote.test'], 'https://remote/blobcat.png');
  });

  test('トークンがあれば認証付きで取りに行く', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final api = _FakeEmojiApi({'a': 'https://e/a.png'});
    final cache = EmojiCache(
      db: db,
      api: api,
      tokenFor: (host) async => host == 'example.test' ? 'tok-1' : null,
    );

    await cache.resolve('example.test');
    expect(api.lastToken, 'tok-1');
  });

  test('取得に失敗した一覧は覚えない（次の呼び出しで取り直す）', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final api = _FakeEmojiApi(const {}, fail: true);
    final cache = EmojiCache(db: db, api: api);

    expect(await cache.resolve('example.test'), isEmpty);
    expect(await cache.resolve('example.test'), isEmpty);
    expect(api.calls, 2);
  });

  test('アカウントの host からは開発用の http でも繋げる', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final api = _FakeEmojiApi({'a': 'http://10.0.2.2:3000/emoji/a.png'});
    final cache = EmojiCache(
      db: db,
      api: api,
      allowInsecureLocal: true,
    );

    final resolved = await cache.resolve('10.0.2.2:3000');
    expect(resolved, {'a': 'http://10.0.2.2:3000/emoji/a.png'});
    expect(api.calls, 1);
  });

  test(':name: だけを短縮名として取り出す', () {
    expect(EmojiCache.shortcodeName(':blobcat:'), 'blobcat');
    expect(EmojiCache.shortcodeName('👍'), isNull);
    expect(EmojiCache.shortcodeName(':'), isNull);
    expect(EmojiCache.shortcodeName(null), isNull);
  });

  test('24 時間以内なら通信しない', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime(2026, 1, 1, 12);
    final api = _FakeEmojiApi({'a': 'https://e/a.png'});
    final cache = EmojiCache(db: db, api: api, now: () => now);

    final first = await cache.resolve('example.test');
    expect(first, {'a': 'https://e/a.png'});
    expect(api.calls, 1);

    // メモリを捨てても、DB が新しければ取りに行かない。
    final again = EmojiCache(db: db, api: api, now: () => now);
    expect(await again.resolve('example.test'), {'a': 'https://e/a.png'});
    expect(api.calls, 1);
  });

  test('期限切れは取り直し、失敗したら古い一覧を使う', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime(2026, 1, 2, 12);
    final api = _FakeEmojiApi({'a': 'https://e/a.png'});
    final cache = EmojiCache(db: db, api: api, now: () => now);
    await cache.resolve('example.test');

    final later = now.add(const Duration(hours: 25));
    final failing = _FakeEmojiApi({}, fail: true);
    final stale = EmojiCache(db: db, api: failing, now: () => later);
    expect(await stale.resolve('example.test'), {'a': 'https://e/a.png'});
    expect(failing.calls, 1);
  });

  test('オフラインではキャッシュだけを使う', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final api = _FakeEmojiApi({'a': 'https://e/a.png'});
    final now = DateTime(2026, 1, 1, 12);
    await EmojiCache(db: db, api: api, now: () => now).resolve('example.test');

    final offline = EmojiCache(
      db: db,
      api: _FakeEmojiApi({}),
      now: () => now.add(const Duration(days: 3)),
    );
    expect(
      await offline.resolve('example.test', allowNetwork: false),
      {'a': 'https://e/a.png'},
    );
  });

  testWidgets('URL が分からない :name: は文字で出す', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            ReactionEmoji(reaction: ':blobcat:'),
            ReactionEmoji(reaction: '👍'),
          ],
        ),
      ),
    );
    expect(find.text(':blobcat:'), findsOneWidget);
    expect(find.text('👍'), findsOneWidget);
  });
}
