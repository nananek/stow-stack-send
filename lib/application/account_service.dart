import 'package:drift/drift.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/account_api.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';
import 'package:uuid/uuid.dart';

/// 承認がまだ返っていない。
class MiAuthPendingException implements Exception {
  const MiAuthPendingException();
}

/// アカウントの追加・一覧・削除。
class AccountService {
  AccountService({
    required this.db,
    required this.tokens,
    MiAuthClient? miAuth,
    MisskeyAccountApi? accountApi,
    Uuid? uuid,
    this.allowInsecureLocal = false,
  }) : _miAuth = miAuth ?? MiAuthClient(),
       _api = accountApi ?? MisskeyAccountApi(),
       _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final TokenStore tokens;
  final MiAuthClient _miAuth;
  final MisskeyAccountApi _api;
  final Uuid _uuid;

  /// 開発時にだけ、ループバックへの平文 http を許す。
  final bool allowInsecureLocal;

  Future<List<AccountRow>> accounts() => (db.select(
    db.accounts,
  )..orderBy([(t) => OrderingTerm(expression: t.addedAt)])).get();

  Future<AccountRow?> find(String id) => (db.select(
    db.accounts,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// MiAuth の承認を確認し、トークンで `i` を叩いてアカウントを保存する。
  ///
  /// まだ承認されていなければ [MiAuthPendingException]。
  Future<AccountRow> addViaMiAuth({
    required Uri base,
    required String session,
  }) async {
    final token = await _miAuth.check(base, session);
    if (token == null) {
      throw const MiAuthPendingException();
    }

    final me = await _api.me(base, token);
    final id = _uuid.v4();
    final tokenRef = 'misskey_token_$id';
    final existing = await accounts();

    await tokens.write(tokenRef, token);
    try {
      await db
          .into(db.accounts)
          .insert(
            AccountsCompanion.insert(
              id: id,
              host: instanceAuthority(base),
              userId: me.id,
              username: me.username,
              displayName: Value(me.name),
              avatarUrl: Value(me.avatarUrl),
              tokenRef: tokenRef,
              addedAt: DateTime.now().millisecondsSinceEpoch,
              // 追加時点から始める。過去の通知は遡らない（design §2.1）。
              lastNotificationFetchedAt: Value(
                DateTime.now().millisecondsSinceEpoch,
              ),
              isPrimary: Value(existing.isEmpty),
            ),
          );
    } catch (_) {
      await tokens.delete(tokenRef);
      rethrow;
    }

    return (db.select(db.accounts)..where((t) => t.id.equals(id))).getSingle();
  }

  /// 同じ行のまま、トークンとプロフィールを取り直す（インスタンスの直し）。
  ///
  /// 下書きは消さない。[MiAuthPendingException] はまだ承認されていない。
  Future<AccountRow> relinkViaMiAuth({
    required String accountId,
    required Uri base,
    required String session,
  }) async {
    final row = await find(accountId);
    if (row == null) {
      throw StateError('no such account: $accountId');
    }

    final token = await _miAuth.check(base, session);
    if (token == null) {
      throw const MiAuthPendingException();
    }
    final me = await _api.me(base, token);

    await tokens.write(row.tokenRef, token);
    await (db.update(db.accounts)..where((t) => t.id.equals(accountId))).write(
      AccountsCompanion(
        host: Value(instanceAuthority(base)),
        userId: Value(me.id),
        username: Value(me.username),
        displayName: Value(me.name),
        avatarUrl: Value(me.avatarUrl),
      ),
    );
    return (db.select(
      db.accounts,
    )..where((t) => t.id.equals(accountId))).getSingle();
  }

  /// 表示名とアイコンだけ取り直す。オフライン・未認証では null を返す。
  Future<AccountRow?> refreshProfile(AccountRow account) async {
    final token = await tokens.read(account.tokenRef);
    if (token == null) {
      return null;
    }
    final base = parseInstanceUri(
      account.host,
      allowInsecureLocal: allowInsecureLocal,
    );
    if (base == null) {
      return null;
    }
    try {
      final me = await _api.me(base, token);
      await (db.update(db.accounts)..where((t) => t.id.equals(account.id)))
          .write(
            AccountsCompanion(
              userId: Value(me.id),
              username: Value(me.username),
              displayName: Value(me.name),
              avatarUrl: Value(me.avatarUrl),
            ),
          );
      return await (db.select(
        db.accounts,
      )..where((t) => t.id.equals(account.id))).getSingle();
    } catch (_) {
      return null;
    }
  }

  /// 全アカウントのプロフィールを取り直す。1 つでも変われば true。
  Future<bool> refreshProfiles() async {
    var changed = false;
    for (final account in await accounts()) {
      if (await refreshProfile(account) != null) {
        changed = true;
      }
    }
    return changed;
  }

  /// 投稿できた時刻を残す（リアクション通知のクールタイムの起点。design §6.2）。
  Future<void> markPosted(String accountId, {int? at}) async {
    final now = at ?? DateTime.now().millisecondsSinceEpoch;
    await (db.update(db.accounts)..where((t) => t.id.equals(accountId)))
        .write(AccountsCompanion(lastPostedAt: Value(now)));
  }

  /// 選択中のアカウントを 1 つだけ true にする。
  Future<void> setPrimary(String id) async {
    await db.transaction(() async {
      await db
          .update(db.accounts)
          .write(const AccountsCompanion(isPrimary: Value(false)));
      await (db.update(db.accounts)..where((t) => t.id.equals(id))).write(
        const AccountsCompanion(isPrimary: Value(true)),
      );
    });
  }

  Future<void> remove(String id) async {
    final row = await (db.select(
      db.accounts,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return;
    }

    await tokens.delete(row.tokenRef);
    await (db.delete(db.accounts)..where((t) => t.id.equals(id))).go();

    if (row.isPrimary) {
      final rest = await accounts();
      if (rest.isNotEmpty) {
        await (db.update(db.accounts)..where((t) => t.id.equals(rest.first.id)))
            .write(const AccountsCompanion(isPrimary: Value(true)));
      }
    }
  }
}
