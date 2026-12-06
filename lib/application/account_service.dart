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
  }) : _miAuth = miAuth ?? MiAuthClient(),
       _api = accountApi ?? MisskeyAccountApi(),
       _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final TokenStore tokens;
  final MiAuthClient _miAuth;
  final MisskeyAccountApi _api;
  final Uuid _uuid;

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
              isPrimary: Value(existing.isEmpty),
            ),
          );
    } catch (_) {
      await tokens.delete(tokenRef);
      rethrow;
    }

    return (db.select(db.accounts)..where((t) => t.id.equals(id))).getSingle();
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
