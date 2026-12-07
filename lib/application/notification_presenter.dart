import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:stowstacksend/application/notification_cooldown.dart';
import 'package:stowstacksend/application/note_probe.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/domain/notification_text.dart';
import 'package:stowstacksend/domain/relation.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/notify/local_notifier.dart';

/// 1 回の提示で何が起きたか。ログにもテストにもこれだけ見せる。
class NotificationPresentation {
  const NotificationPresentation({
    this.shown = 0,
    this.updated = 0,
    this.waiting = 0,
    this.hiddenReactions = 0,
  });

  /// 新しく出したノートの数。
  final int shown;

  /// 既存の通知を更新したノートの数。
  final int updated;

  /// クールタイム待ちで見送ったノートの数。
  final int waiting;

  /// 非表示にしたリアクションの合計。
  final int hiddenReactions;

  int get total => shown + updated;

  @override
  String toString() =>
      'NotificationPresentation(shown: $shown, updated: $updated, '
      'waiting: $waiting, hidden: $hiddenReactions)';
}

/// 未通知のリアクション・返信・引用をノート単位の通知にする
/// （design §6.1〜§6.3 / §9.9）。
///
/// `notifications` のうち `notifiedAt` が null の行だけを起点にし、同じ
/// `myNoteId` の行をまとめて 1 通にする。通知 ID は `note_notifications` 表で
/// 固定し、同じノートへの追加は同じ ID を更新する（鳴らし直さない）。
class NotificationPresenter {
  NotificationPresenter({
    required this.db,
    required this.settings,
    required this.relations,
    required this.notifier,
    this.followUps,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AppDatabase db;
  final SettingsService settings;
  final RelationCache relations;
  final LocalNotifier notifier;

  /// 後追いプローブの結果（design §7.6）。無ければ追記の行は出さない。
  final NoteFollowUpSource? followUps;
  final DateTime Function() _now;

  /// 未通知をまとめて出す。
  ///
  /// [allowNetwork] が false のとき（オフライン）は関係キャッシュだけを使う。
  /// 取得済みの行はそのまま提示し、クールタイム中のノートは次の機会に回す。
  Future<NotificationPresentation> present({bool allowNetwork = true}) async {
    final now = _now().millisecondsSinceEpoch;

    // 「リアクションと返信」がオフなら、返信・引用も含めて出さない。
    if (!await settings.reactionsEnabled()) {
      return const NotificationPresentation();
    }
    final policy = await settings.reactionDisplayPolicy();

    final accounts = await db.select(db.accounts).get();
    var shown = 0;
    var updated = 0;
    var waiting = 0;
    var hiddenTotal = 0;

    for (final account in accounts) {
      final pending = await _pending(account.id);
      if (pending.isEmpty) {
        continue;
      }
      final myNoteIds = <String>{
        for (final row in pending)
          if (row.myNoteId != null) row.myNoteId!,
      };
      if (myNoteIds.isEmpty) {
        continue;
      }

      final cooldownAt = cooldownUntil(
        lastPostedAt: account.lastPostedAt,
        cooldownUntilCache: account.cooldownUntil,
      );

      for (final myNoteId in myNoteIds) {
        final rows = await _rowsFor(account.id, myNoteId);
        if (rows.isEmpty) {
          continue;
        }

        final existing = await _noteNotification(account.id, myNoteId);
        if (existing == null) {
          // 最初の 1 通は、投稿クールタイムと最初の反応から 15 分の
          // プローブ待ちの両方が明けるまで出さない（design §6.2）。
          final readyAt = noteNotificationReadyAt(
            earliestEventAt: rows.first.createdAt,
            cooldownUntilAt: cooldownAt,
          );
          if (!isNotificationReady(now: now, readyAt: readyAt)) {
            waiting++;
            continue;
          }
        }

        // プローブが 5xx・通信断で終わっていれば、本文を確定できないので
        // 次の Wi-Fi まで待つ（design §6.2）。probedAt は立っていない。
        if (followUps?.isProbePending(account.id, myNoteId) ?? false) {
          waiting++;
          continue;
        }

        final text = await _buildText(
          account: account,
          myNoteId: myNoteId,
          rows: rows,
          policy: policy,
          allowNetwork: allowNetwork,
        );
        if (text.isEmpty) {
          // 壊れた payload などで何も作れない行を永久に残さない。
          await _markNotified(account.id, myNoteId, now);
          continue;
        }

        final androidId = existing?.androidId ?? await _allocateAndroidId();
        await notifier.show(
          LocalNotification(
            id: androidId,
            channel: LocalNotificationChannel.reactions,
            title: text.title,
            body: text.body,
            lines: text.lines,
            payload: myNoteId,
            groupKey: 'reactions:${account.id}',
            // 同じノートの追加は同じ ID を黙って更新する（design §6.1）。
            onlyAlertOnce: existing != null,
            privacy: text.privacy == NotificationPrivacy.cw
                ? LocalNotificationPrivacy.cw
                : LocalNotificationPrivacy.normal,
          ),
        );

        await _markNotified(account.id, myNoteId, now);
        await _saveNoteNotification(
          accountId: account.id,
          myNoteId: myNoteId,
          androidId: androidId,
          now: now,
          hiddenReactionCount: text.hiddenReactionCount,
        );

        hiddenTotal += text.hiddenReactionCount;
        if (existing == null) {
          shown++;
        } else {
          updated++;
        }
      }
    }

    return NotificationPresentation(
      shown: shown,
      updated: updated,
      waiting: waiting,
      hiddenReactions: hiddenTotal,
    );
  }

  Future<NotificationText> _buildText({
    required AccountRow account,
    required String myNoteId,
    required List<NotificationRow> rows,
    required ReactionDisplayPolicy policy,
    required bool allowNetwork,
  }) async {
    final reactionRows = [
      for (final row in rows)
        if (row.type == 'reaction') row,
    ];

    final resolved = await relations.resolve(
      account: account,
      userIds: [
        for (final row in reactionRows)
          if (row.userId != null) row.userId!,
      ],
      allowNetwork: allowNetwork,
    );
    final filtered = filterReactions<NotificationRow>(
      policy: policy,
      items: reactionRows,
      actorIdOf: (row) => row.userId,
      relationOf: (userId) => resolved[userId],
    );

    final events = <NotificationEvent>[];
    for (final row in rows) {
      if (row.type == 'reply' || row.type == 'quote') {
        final event = _eventOf(row);
        if (event != null) {
          events.add(event);
        }
      }
    }
    final probed = followUps?.resultFor(account.id, myNoteId);
    for (final row in filtered.visible) {
      final event = _eventOf(
        row,
        relationLabel: _relationLabel(
          row.userId == null ? null : resolved[row.userId],
        ),
        followUp: probed?.hitFor(row.userId),
        followUpSearched: probed?.searchedFor(row.userId) ?? false,
      );
      if (event != null) {
        events.add(event);
      }
    }

    final myNote = _myNoteFields(reactionRows);
    return buildNotificationText(
      events: events,
      hiddenReactionCount: filtered.hiddenCount,
      contentWarning: myNote.contentWarning,
      myNoteExcerpt: myNote.excerpt,
    );
  }

  /// リアクションの `note` は自分のノートそのもの。抜粋と CW をここから取る。
  ({String? excerpt, String? contentWarning}) _myNoteFields(
    List<NotificationRow> reactionRows,
  ) {
    String? excerpt;
    String? contentWarning;
    for (final row in reactionRows) {
      final note = _payload(row)?['note'];
      if (note is! Map) {
        continue;
      }
      contentWarning ??= _string(note['cw']);
      excerpt ??= _string(note['text']);
    }
    return (excerpt: excerpt, contentWarning: contentWarning);
  }

  NotificationEvent? _eventOf(
    NotificationRow row, {
    String? relationLabel,
    ProbeNoteHit? followUp,
    bool followUpSearched = false,
  }) {
    final payload = _payload(row);
    final user = payload?['user'];
    final note = payload?['note'];
    final handle = _handleOf(user is Map ? user : null);
    final noteMap = note is Map ? note : null;

    switch (row.type) {
      case 'reply':
        return NotificationEvent.reply(
          actorHandle: handle,
          text: _string(noteMap?['text']),
          contentWarning: _string(noteMap?['cw']),
          createdAt: row.createdAt,
        );
      case 'quote':
        return NotificationEvent.quote(
          actorHandle: handle,
          text: _string(noteMap?['text']),
          contentWarning: _string(noteMap?['cw']),
          createdAt: row.createdAt,
        );
      case 'reaction':
        return NotificationEvent.reaction(
          actorHandle: handle,
          text: row.reaction,
          relationLabel: relationLabel,
          createdAt: row.createdAt,
          followUpText: followUp?.text,
          followUpAt: followUp?.createdAt,
          followUpSearched: followUpSearched,
        );
      default:
        return null;
    }
  }

  String? _relationLabel(RelationSnapshot? relation) {
    if (relation == null) {
      return null;
    }
    if (relation.isMutual) {
      return '相互フォロー';
    }
    if (relation.isFollowing) {
      return 'フォロー中';
    }
    if (relation.isFollowed) {
      return 'フォロワー';
    }
    return null;
  }

  Map<String, dynamic>? _payload(NotificationRow row) {
    try {
      final decoded = jsonDecode(row.payloadJson);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  String? _handleOf(Map? user) {
    final username = _string(user?['username']);
    if (username == null) {
      return null;
    }
    final host = _string(user?['host']);
    return host == null ? '@$username' : '@$username@$host';
  }

  static String? _string(Object? value) {
    if (value is! String) {
      return null;
    }
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Future<List<NotificationRow>> _pending(String accountId) =>
      (db.select(db.notifications)
            ..where(
              (t) => t.accountId.equals(accountId) & t.notifiedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  Future<List<NotificationRow>> _rowsFor(String accountId, String myNoteId) =>
      (db.select(db.notifications)
            ..where(
              (t) =>
                  t.accountId.equals(accountId) & t.myNoteId.equals(myNoteId),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  Future<NoteNotificationRow?> _noteNotification(
    String accountId,
    String myNoteId,
  ) =>
      (db.select(db.noteNotifications)..where(
            (t) => t.accountId.equals(accountId) & t.myNoteId.equals(myNoteId),
          ))
          .getSingleOrNull();

  /// 反応用の通知 ID を 1 つ払い出す（design §9.9）。
  ///
  /// 固定 ID（下書きスタック・同期失敗）と衝突しないよう 2000 から始める。
  Future<int> _allocateAndroidId() async {
    final rows = await db.select(db.noteNotifications).get();
    var maxId = NotificationIds.reactionBase - 1;
    for (final row in rows) {
      if (row.androidId > maxId) {
        maxId = row.androidId;
      }
    }
    return maxId + 1;
  }

  Future<void> _markNotified(String accountId, String myNoteId, int now) async {
    await (db.update(db.notifications)..where(
          (t) =>
              t.accountId.equals(accountId) &
              t.myNoteId.equals(myNoteId) &
              t.notifiedAt.isNull(),
        ))
        .write(NotificationsCompanion(notifiedAt: Value(now)));
  }

  Future<void> _saveNoteNotification({
    required String accountId,
    required String myNoteId,
    required int androidId,
    required int now,
    required int hiddenReactionCount,
  }) async {
    await db
        .into(db.noteNotifications)
        .insertOnConflictUpdate(
          NoteNotificationsCompanion.insert(
            accountId: accountId,
            myNoteId: myNoteId,
            androidId: androidId,
            lastNotifiedAt: now,
            hiddenReactionCount: Value(hiddenReactionCount),
          ),
        );
  }
}
