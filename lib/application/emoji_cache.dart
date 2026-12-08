import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/emoji_api.dart';

/// カスタム絵文字の解決（`:name:` → 画像 URL）。
///
/// インスタンスごとに 24 時間キャッシュする。オフラインや取得失敗では、
/// 期限切れでも前回の一覧を返す（古くても、名前を出せないよりまし）。
class EmojiCache {
  EmojiCache({
    required this.db,
    EmojiApi? api,
    DateTime Function()? now,
    this.allowInsecureLocal = false,
    this.tokenFor,
  }) : _api = api ?? EmojiApi(),
       _now = now ?? DateTime.now;

  /// その host のトークン。`/api/emojis` を認証必須にしている
  /// インスタンスでも一覧を取れるようにするため。
  final Future<String?> Function(String host)? tokenFor;

  /// キャッシュの寿命。
  static const Duration ttl = Duration(hours: 24);

  final AppDatabase db;
  final EmojiApi _api;
  final DateTime Function() _now;
  final bool allowInsecureLocal;

  final Map<String, Map<String, String>> _memory = {};

  /// `:name:` なら名前を、そうでなければ null。
  static String? shortcodeName(String? reaction) {
    if (reaction == null || reaction.length < 3) {
      return null;
    }
    if (!reaction.startsWith(':') || !reaction.endsWith(':')) {
      return null;
    }
    final name = reaction.substring(1, reaction.length - 1);
    return name.isEmpty ? null : name;
  }

  /// [host の name → url。`allowNetwork` が false ならキャッシュだけを見る。
  Future<Map<String, String>> resolve(
    String host, {
    bool allowNetwork = true,
  }) async {
    final cached = _memory[host];
    if (cached != null) {
      return cached;
    }

    final rows = await (db.select(db.customEmojis)
          ..where((t) => t.host.equals(host)))
        .get();
    final fresh = rows.isNotEmpty &&
        _now().millisecondsSinceEpoch - rows.first.cachedAt <
            ttl.inMilliseconds;

    if (fresh || !allowNetwork) {
      final map = {for (final row in rows) row.name: row.url};
      _memory[host] = map;
      return map;
    }

    // アカウント表の host は scheme を持たない。`parseInstanceUri` に渡すと
    // 常に https を補うので、開発用の http（10.0.2.2 など）に繋がらない。
    final base = instanceBaseUri(host, allowInsecureLocal: allowInsecureLocal);
    if (base.host.isEmpty) {
      final map = {for (final row in rows) row.name: row.url};
      _memory[host] = map;
      return map;
    }

    try {
      final token = await tokenFor?.call(host);
      final fetched = await _api.fetch(base, token: token);
      final now = _now().millisecondsSinceEpoch;
      await db.transaction(() async {
        await (db.delete(db.customEmojis)..where((t) => t.host.equals(host)))
            .go();
        for (final entry in fetched.entries) {
          await db
              .into(db.customEmojis)
              .insert(
                CustomEmojisCompanion.insert(
                  host: host,
                  name: entry.key,
                  url: entry.value,
                  cachedAt: now,
                ),
              );
        }
      });
      _memory[host] = fetched;
      return fetched;
    } catch (_) {
      // 失敗は覚えない。覚えると、そのセッションの間ずっと絵文字が出なくなる
      // （オフラインで開いたあと繋がっても直らない）。
      return {for (final row in rows) row.name: row.url};
    }
  }

  /// リアクションに使う短縮名 → URL を、必要な host ぶんだけ揃える。
  ///
  /// `:name:` はアカウントのインスタンスの一覧で引く。`name@host` の
  /// リモート絵文字は、その host の一覧（`/api/emojis`）まで取りに行く。
  /// Misskey の `emojis` は自分のローカル絵文字しか返さないため、
  /// 追加の 1 回が要る。取れなければ文字のままにする。
  Future<Map<String, String>> resolveForReactions(
    String host,
    Iterable<String?> reactions, {
    int maxRemoteHosts = 3,
  }) async {
    final out = {...await resolve(host)};
    final missing = <String, String>{}; // name@host -> host
    for (final reaction in reactions) {
      final name = shortcodeName(reaction);
      if (name == null || out.containsKey(name)) {
        continue;
      }
      final at = name.indexOf('@');
      if (at <= 0 || at == name.length - 1) {
        continue;
      }
      missing[name] = name.substring(at + 1);
    }
    var fetched = 0;
    for (final remoteHost in missing.values.toSet()) {
      if (fetched >= maxRemoteHosts) {
        break;
      }
      fetched++;
      final urls = await resolve(remoteHost);
      urls.forEach((name, url) {
        out.putIfAbsent('$name@$remoteHost', () => url);
      });
    }
    return out;
  }
}
