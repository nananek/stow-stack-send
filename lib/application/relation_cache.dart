import 'package:drift/drift.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/domain/relation.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/relation_api.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// フォロー関係の取得とキャッシュ（design §6.4）。
///
/// 48 人がリアクションしていれば 1 リクエスト（50 件ずつ）で済ませ、結果を
/// 24 時間持つ。オフラインではキャッシュだけを使い、取れないものは
/// 判定できないものとして扱う（[judgeReaction] が非表示にする）。
class RelationCache {
  RelationCache({
    required this.db,
    required this.tokens,
    RelationApi? api,
    DateTime Function()? now,
    this.allowInsecureLocal = false,
    this.batchSize = MisskeyRelationApi.maxBatchSize,
  }) : _api = api ?? MisskeyRelationApi(),
       _now = now ?? DateTime.now;

  /// キャッシュの寿命。過ぎたら取り直す（design §6.4）。
  static const Duration ttl = Duration(hours: 24);

  final AppDatabase db;
  final TokenStore tokens;
  final RelationApi _api;
  final DateTime Function() _now;

  /// 開発時にだけ、ループバックへの平文 http を許す。
  final bool allowInsecureLocal;

  /// 配列版に一度で渡す件数。
  final int batchSize;

  /// [userIds] の関係を返す。取れたものだけが入る（null 埋めはしない）。
  ///
  /// [allowNetwork] が false のとき（オフライン）は通信せず、期限切れでも
  /// キャッシュをそのまま返す。通信に失敗したときも同じ。
  Future<Map<String, RelationSnapshot>> resolve({
    required AccountRow account,
    required Iterable<String> userIds,
    bool allowNetwork = true,
  }) async {
    final wanted = userIds.where((id) => id.isNotEmpty).toSet();
    if (wanted.isEmpty) {
      return <String, RelationSnapshot>{};
    }

    final now = _now().millisecondsSinceEpoch;
    final rows =
        await (db.select(db.relations)..where(
              (t) => t.accountId.equals(account.id) & t.userId.isIn(wanted),
            ))
            .get();
    final resolved = <String, RelationSnapshot>{
      for (final row in rows) row.userId: _fromRow(row),
    };

    final needed = [
      for (final id in wanted)
        if (_isStale(resolved[id], now)) id,
    ];
    if (needed.isEmpty || !allowNetwork) {
      return resolved;
    }

    final token = await tokens.read(account.tokenRef);
    if (token == null || token.isEmpty) {
      return resolved;
    }
    final base = instanceBaseUri(
      account.host,
      allowInsecureLocal: allowInsecureLocal,
    );

    for (final chunk in _chunks(needed, batchSize)) {
      try {
        final fetched = chunk.length == 1
            ? await _fetchOne(base: base, token: token, userId: chunk.single)
            : await _api.many(base: base, token: token, userIds: chunk);
        for (final snapshot in fetched) {
          if (!wanted.contains(snapshot.userId)) {
            continue;
          }
          final stamped = snapshot.withCachedAt(now);
          resolved[snapshot.userId] = stamped;
          await _save(account.id, stamped);
        }
      } catch (_) {
        // 一時的な失敗。期限切れのキャッシュがあるならそれを返す。
        // 無ければ、その相手は判定できないまま（次の取得で埋まる）。
      }
    }
    return resolved;
  }

  Future<List<RelationSnapshot>> _fetchOne({
    required Uri base,
    required String token,
    required String userId,
  }) async {
    final snapshot = await _api.one(base: base, token: token, userId: userId);
    return [?snapshot];
  }

  bool _isStale(RelationSnapshot? cached, int now) {
    if (cached == null) {
      return true;
    }
    final at = cached.cachedAt;
    if (at == null) {
      return true;
    }
    return now - at >= ttl.inMilliseconds;
  }

  RelationSnapshot _fromRow(RelationRow row) => RelationSnapshot(
    userId: row.userId,
    isFollowing: row.isFollowing,
    isFollowed: row.isFollowed,
    isBlocking: row.isBlocking,
    isBlocked: row.isBlocked,
    cachedAt: row.cachedAt,
  );

  Future<void> _save(String accountId, RelationSnapshot snapshot) async {
    await db
        .into(db.relations)
        .insertOnConflictUpdate(
          RelationsCompanion.insert(
            accountId: accountId,
            userId: snapshot.userId,
            isFollowing: Value(snapshot.isFollowing),
            isFollowed: Value(snapshot.isFollowed),
            isBlocking: Value(snapshot.isBlocking),
            isBlocked: Value(snapshot.isBlocked),
            cachedAt: snapshot.cachedAt ?? _now().millisecondsSinceEpoch,
          ),
        );
  }

  static Iterable<List<T>> _chunks<T>(List<T> values, int size) sync* {
    for (var i = 0; i < values.length; i += size) {
      yield values.sublist(
        i,
        i + size > values.length ? values.length : i + size,
      );
    }
  }
}
