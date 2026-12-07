import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/domain/relation.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/relation_api.dart';

import 'support/fakes.dart';

const int _nowMs = 1700000000000;
const Duration _ttl = Duration(hours: 24);

class World {
  World({
    required this.db,
    required this.tokens,
    required this.api,
    required this.clock,
  }) {
    cache = RelationCache(db: db, tokens: tokens, api: api, now: () => clock);
  }

  final AppDatabase db;
  final MemoryTokenStore tokens;
  final FakeRelationApi api;
  late final RelationCache cache;

  /// テストから進める時計。[RelationCache] は毎回この値を見る。
  DateTime clock;

  late final AccountRow account;

  Future<List<RelationRow>> rows() => (db.select(
    db.relations,
  )..orderBy([(t) => OrderingTerm.asc(t.userId)])).get();
}

Future<World> makeWorld({bool withToken = true}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final tokens = MemoryTokenStore();
  final api = FakeRelationApi();
  await seedAccount(
    db,
    id: 'a1',
    tokenRef: 'ref-a1',
    tokens: withToken ? tokens : null,
  );
  final account = await (db.select(db.accounts)).getSingle();
  final world = World(
    db: db,
    tokens: tokens,
    api: api,
    clock: DateTime.fromMillisecondsSinceEpoch(_nowMs, isUtc: true),
  );
  world.account = account;
  return world;
}

RelationSnapshot relation(
  String userId, {
  bool isFollowing = false,
  bool isFollowed = false,
  bool isBlocking = false,
  bool isBlocked = false,
}) => RelationSnapshot(
  userId: userId,
  isFollowing: isFollowing,
  isFollowed: isFollowed,
  isBlocking: isBlocking,
  isBlocked: isBlocked,
);

void main() {
  test('1 人なら単数版で引き、結果をキャッシュする', () async {
    final w = await makeWorld();
    w.api.data['u1'] = relation('u1', isFollowing: true, isFollowed: true);

    final resolved = await w.cache.resolve(account: w.account, userIds: ['u1']);

    expect(w.api.oneCalls, ['u1']);
    expect(w.api.manyCalls, isEmpty);
    expect(resolved['u1']!.isMutual, isTrue);

    final cached = await w.rows();
    expect(cached, hasLength(1));
    expect(cached.single.userId, 'u1');
    expect(cached.single.isFollowing, isTrue);
    expect(cached.single.isFollowed, isTrue);
    expect(cached.single.cachedAt, _nowMs);
    await w.db.close();
  });

  test('24 時間は取り直さない', () async {
    final w = await makeWorld();
    w.api.data['u1'] = relation('u1', isFollowing: true);

    await w.cache.resolve(account: w.account, userIds: ['u1']);
    w.clock = w.clock.add(_ttl - const Duration(minutes: 1));
    final resolved = await w.cache.resolve(account: w.account, userIds: ['u1']);

    expect(w.api.oneCalls, hasLength(1));
    expect(resolved['u1']!.isFollowing, isTrue);
    expect((await w.rows()).single.cachedAt, _nowMs);
    await w.db.close();
  });

  test('24 時間を過ぎたら取り直して上書きする', () async {
    final w = await makeWorld();
    w.api.data['u1'] = relation('u1', isFollowing: true);
    await w.cache.resolve(account: w.account, userIds: ['u1']);

    w.clock = w.clock.add(_ttl);
    w.api.data['u1'] = relation('u1', isFollowed: true);
    final resolved = await w.cache.resolve(account: w.account, userIds: ['u1']);

    expect(w.api.oneCalls, hasLength(2));
    expect(resolved['u1']!.isFollowing, isFalse);
    expect(resolved['u1']!.isFollowed, isTrue);

    final cached = await w.rows();
    expect(cached, hasLength(1));
    expect(cached.single.isFollowing, isFalse);
    expect(cached.single.cachedAt, _nowMs + _ttl.inMilliseconds);
    await w.db.close();
  });

  test('複数は 50 件ずつの配列版に分ける', () async {
    final w = await makeWorld();
    final ids = [for (var i = 0; i < 120; i++) 'u$i'];
    for (final id in ids) {
      w.api.data[id] = relation(id, isFollowing: true);
    }

    final resolved = await w.cache.resolve(account: w.account, userIds: ids);

    expect(w.api.manyCalls.map((c) => c.length), [50, 50, 20]);
    expect(w.api.oneCalls, isEmpty);
    expect(resolved, hasLength(120));
    expect(await w.rows(), hasLength(120));
    await w.db.close();
  });

  test('端数 1 件は単数版に切り替える', () async {
    final w = await makeWorld();
    final ids = [for (var i = 0; i < 51; i++) 'u$i'];
    for (final id in ids) {
      w.api.data[id] = relation(id);
    }

    await w.cache.resolve(account: w.account, userIds: ids);

    expect(w.api.manyCalls.map((c) => c.length), [50]);
    expect(w.api.oneCalls, ['u50']);
    await w.db.close();
  });

  test('期限切れのキャッシュがあれば、その相手だけ取り直す', () async {
    final w = await makeWorld();
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'fresh',
      isFollowing: true,
      isFollowed: true,
      cachedAt: _nowMs - const Duration(hours: 1).inMilliseconds,
    );
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'stale',
      isFollowing: true,
      cachedAt: _nowMs - (_ttl.inMilliseconds + 1000),
    );
    w.api.data['stale'] = relation('stale', isFollowed: true);

    final resolved = await w.cache.resolve(
      account: w.account,
      userIds: ['fresh', 'stale'],
    );

    expect(w.api.oneCalls, ['stale']);
    expect(w.api.manyCalls, isEmpty);
    expect(resolved['fresh']!.isMutual, isTrue);
    expect(resolved['stale']!.isFollowed, isTrue);
    expect(resolved['stale']!.isFollowing, isFalse);
    await w.db.close();
  });

  test('オフラインでは通信せず、期限切れでもキャッシュを返す', () async {
    final w = await makeWorld();
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'u1',
      isFollowing: true,
      isFollowed: true,
      cachedAt: _nowMs - (_ttl.inMilliseconds * 2),
    );

    final resolved = await w.cache.resolve(
      account: w.account,
      userIds: ['u1'],
      allowNetwork: false,
    );

    expect(w.api.oneCalls, isEmpty);
    expect(w.api.manyCalls, isEmpty);
    expect(resolved['u1']!.isMutual, isTrue);
    expect(
      (await w.rows()).single.cachedAt,
      _nowMs - (_ttl.inMilliseconds * 2),
    );
    await w.db.close();
  });

  test('通信に失敗したら、期限切れのキャッシュをそのまま返す', () async {
    final w = await makeWorld();
    final at = _nowMs - (_ttl.inMilliseconds + 1000);
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'u1',
      isFollowed: true,
      cachedAt: at,
    );
    w.api.failWith = const RelationFetchException(
      statusCode: 503,
      message: 'サーバーが混んでいます',
    );

    final resolved = await w.cache.resolve(account: w.account, userIds: ['u1']);

    expect(w.api.oneCalls, ['u1']);
    expect(resolved['u1']!.isFollowed, isTrue);
    expect((await w.rows()).single.cachedAt, at);
    await w.db.close();
  });

  test('キャッシュが無く通信もできなければ、その相手は返らない', () async {
    final w = await makeWorld();
    w.api.failWith = const RelationFetchException(message: 'インスタンスに接続できません');

    final resolved = await w.cache.resolve(
      account: w.account,
      userIds: ['u1', 'u2'],
    );

    expect(resolved, isEmpty);
    expect(await w.rows(), isEmpty);
    await w.db.close();
  });

  test('トークンが無ければキャッシュだけを使う', () async {
    final w = await makeWorld(withToken: false);
    await seedRelation(
      w.db,
      accountId: 'a1',
      userId: 'u1',
      isFollowing: true,
      cachedAt: _nowMs,
    );

    final resolved = await w.cache.resolve(
      account: w.account,
      userIds: ['u1', 'u2'],
    );

    expect(w.api.oneCalls, isEmpty);
    expect(w.api.manyCalls, isEmpty);
    expect(resolved.keys, ['u1']);
    await w.db.close();
  });
}
