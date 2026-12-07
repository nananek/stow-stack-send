import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/notification_api.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// 取得 1 回ぶんの結果。UI もログもこれだけ見ればよい。
class NotificationSyncSummary {
  const NotificationSyncSummary({
    required this.sinceDate,
    required this.untilDate,
    this.pages = 0,
    this.received = 0,
    this.inserted = 0,
    this.discarded = 0,
    this.cursorAfter,
    this.tokenMissing = false,
  });

  /// カーソルが無かったので何も取らなかった（[cursorAfter] に now が入る）。
  const NotificationSyncSummary.cursorInitialized(int cursor)
    : sinceDate = cursor,
      untilDate = cursor,
      pages = 0,
      received = 0,
      inserted = 0,
      discarded = 0,
      cursorAfter = cursor,
      tokenMissing = false;

  /// 問い合わせた範囲の下端（ms）。カーソルの 60 秒手前から。
  final int sinceDate;

  /// 問い合わせた範囲の上端（ms）。呼び出し時刻。
  final int untilDate;

  /// `i/notifications` を叩いた回数。
  final int pages;

  /// 応答に含まれていた通知の総数（重複を含む）。
  final int received;

  /// 新しく保存した行数。
  final int inserted;

  /// 型・payload の都合で捨てた件数（design §2.2）。
  final int discarded;

  /// 保存後のカーソル（ms）。取得しなかったときは変わらない。
  final int? cursorAfter;

  /// トークンが無くて何もしなかった。
  final bool tokenMissing;

  @override
  String toString() =>
      'NotificationSyncSummary(pages: $pages, received: $received, '
      'inserted: $inserted, discarded: $discarded)';
}

/// テストで差し替えられる取得の口。
///
/// [NotificationPresenter] やコーディネータは、取得の実装ではなくこの抽象に
/// 依存する。本番では [NotificationService] が実装する。
abstract class NotificationFetcher {
  Future<NotificationSyncSummary> fetch(AccountRow account);
}

/// 通知の取得と保存（design §2.1 / §2.2 / §6.3）。
///
/// `i/notifications` を時間カーソルで引き、`(accountId, notificationId)` の
/// 一意制約で重複を落として `notifications` に入れる。表示ポリシーの判定は
/// ここではしない（[filterReactions] の仕事）。非表示にしてもカーソルは進める
/// ので、判定を後段に置いても取りこぼさない。
class NotificationService implements NotificationFetcher {
  NotificationService({
    required this.db,
    required this.tokens,
    NotificationApi? api,
    DateTime Function()? now,
    this.allowInsecureLocal = false,
    this.includeTypes = defaultIncludeTypes,
    this.limit = 30,
    this.overlap = const Duration(seconds: 60),
    this.maxPages = 40,
  }) : _api = api ?? MisskeyNotificationApi(),
       _now = now ?? DateTime.now;

  /// 取得する型は固定（design §2.2）。増やすとノート本文を含む payload が増える。
  static const List<String> defaultIncludeTypes = [
    'reaction',
    'reply',
    'quote',
  ];

  /// 1 ページの件数（design §2.1）。
  static const int pageSize = 30;

  final AppDatabase db;
  final TokenStore tokens;
  final NotificationApi _api;
  final DateTime Function() _now;

  /// 開発時にだけ、ループバックへの平文 http を許す。
  final bool allowInsecureLocal;

  final List<String> includeTypes;
  final int limit;

  /// カーソルの重なり。時計ずれと取りこぼし対策（design §2.1）。
  final Duration overlap;

  /// 1 回の同期で叩く上限。レート制限（30 回/30 秒）に対する歯止め。
  final int maxPages;

  /// [account] の通知を取って保存する。
  ///
  /// 途中で失敗したら例外を投げ、カーソルは進めない。次の呼び出しは同じ
  /// 範囲をもう一度引き、一意制約が重複を落とす。
  @override
  Future<NotificationSyncSummary> fetch(AccountRow account) async {
    final now = _now().millisecondsSinceEpoch;
    final token = await tokens.read(account.tokenRef);
    if (token == null || token.isEmpty) {
      return NotificationSyncSummary(
        sinceDate: 0,
        untilDate: now,
        cursorAfter: account.lastNotificationFetchedAt,
        tokenMissing: true,
      );
    }

    final lastFetched = account.lastNotificationFetchedAt;
    if (lastFetched == null) {
      // 追加時に now を入れているので、ここに来るのは移行前のアカウントだけ。
      // 過去の通知は遡らない（design §2.1 の 1）。
      await _saveCursor(account.id, now);
      return NotificationSyncSummary.cursorInitialized(now);
    }

    var sinceDate = lastFetched - overlap.inMilliseconds;
    if (sinceDate < 0) {
      sinceDate = 0;
    }
    if (sinceDate > now) {
      // 端末の時計が戻った。狭い範囲で 1 回引く。
      sinceDate = now;
    }
    final untilDate = now;

    final base = instanceBaseUri(
      account.host,
      allowInsecureLocal: allowInsecureLocal,
    );

    var pages = 0;
    var received = 0;
    var inserted = 0;
    var discarded = 0;
    String? untilId;
    int? oldestCreatedAt;
    var exhausted = false;

    while (pages < maxPages) {
      final page = await _api.fetch(
        base: base,
        token: token,
        includeTypes: includeTypes,
        limit: limit,
        sinceDate: sinceDate,
        untilDate: untilDate,
        untilId: untilId,
      );
      pages++;
      if (page.isEmpty) {
        exhausted = true;
        break;
      }
      received += page.length;

      // 古い順に処理する（design §2.1 の 3）。
      final sorted = [...page]
        ..sort((a, b) {
          final byTime = a.createdAt.compareTo(b.createdAt);
          return byTime != 0 ? byTime : a.id.compareTo(b.id);
        });
      final oldest = sorted.first;
      oldestCreatedAt = oldest.createdAt;

      for (final notification in sorted) {
        if (!includeTypes.contains(notification.type)) {
          discarded++;
          continue;
        }
        final myNoteId = notification.myNoteId;
        if (myNoteId == null || notification.userId == null) {
          // まとめる先が分からない。このアプリの対象外として捨てる（§2.2）。
          discarded++;
          continue;
        }
        final row = await db
            .into(db.notifications)
            .insertReturningOrNull(
              NotificationsCompanion.insert(
                id: '${account.id}:${notification.id}',
                accountId: account.id,
                notificationId: notification.id,
                type: notification.type,
                userId: Value(notification.userId),
                noteId: Value(notification.noteId),
                myNoteId: Value(myNoteId),
                reaction: Value(notification.reaction),
                payloadJson: jsonEncode(notification.raw),
                createdAt: notification.createdAt,
                fetchedAt: now,
              ),
              // 既にある (accountId, notificationId) は黙って捨てる。
              mode: InsertMode.insertOrIgnore,
            );
        if (row != null) {
          inserted++;
        }
      }

      if (page.length < limit) {
        exhausted = true;
        break;
      }
      // まだ古いものがあるかもしれない。最古の ID より前を次に引く（§2.1 の 5）。
      untilId = oldest.id;
    }

    // 取りきれなかったときは、最古まで戻して次回に続きを引かせる。
    final cursorAfter = exhausted || oldestCreatedAt == null
        ? untilDate
        : oldestCreatedAt;
    await _saveCursor(account.id, cursorAfter);

    return NotificationSyncSummary(
      sinceDate: sinceDate,
      untilDate: untilDate,
      pages: pages,
      received: received,
      inserted: inserted,
      discarded: discarded,
      cursorAfter: cursorAfter,
    );
  }

  Future<void> _saveCursor(String accountId, int cursor) async {
    await (db.update(db.accounts)..where((t) => t.id.equals(accountId))).write(
      AccountsCompanion(lastNotificationFetchedAt: Value(cursor)),
    );
  }
}
