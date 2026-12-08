/// アプリ内の通知一覧・詳細のための読み取り（design §6.1 / §6.5）。
///
/// `notifications` には `i/notifications` の 1 件がそのまま `payloadJson` に
/// 入っている（design §9.4）。ここでは DB に問い合わせず、渡された行の
/// 集約と payload の解読だけを行う。画面とテストの両方がこれを使う。
library;

import 'dart:convert';

import 'package:stowstacksend/infrastructure/db/database.dart';

/// 1 つの自分のノートに集約した通知。
///
/// 同じノートへの追加は、OS 通知と同じく 1 行にまとめる（design §6.1）。
class NotificationNoteGroup {
  const NotificationNoteGroup({
    required this.accountId,
    required this.myNoteId,
    required this.rows,
    required this.noteText,
    required this.contentWarning,
    required this.latestAt,
    required this.reactionCount,
    required this.replyCount,
    required this.quoteCount,
  });

  final String accountId;
  final String myNoteId;

  /// 新しい順。
  final List<NotificationRow> rows;

  /// 自分のノートの本文。無ければ null。
  final String? noteText;

  /// 自分のノートの CW。無ければ null。
  final String? contentWarning;

  /// 最新の通知時刻（ms）。
  final int latestAt;

  final int reactionCount;
  final int replyCount;
  final int quoteCount;

  int get totalCount => reactionCount + replyCount + quoteCount;

  /// 種類の内訳。例: `❤ 3・↩ 1`。
  String get breakdown {
    final parts = <String>[
      if (reactionCount > 0) '❤ $reactionCount',
      if (replyCount > 0) '↩ $replyCount',
      if (quoteCount > 0) '❝ $quoteCount',
    ];
    return parts.join('・');
  }
}

/// `myNoteId` ごとにまとめ、新しいノート順に返す。
///
/// `myNoteId` が無い行は保存されない前提（design §9.4）なので読み飛ばす。
List<NotificationNoteGroup> groupNotifications(Iterable<NotificationRow> rows) {
  final byNote = <String, List<NotificationRow>>{};
  for (final row in rows) {
    final myNoteId = row.myNoteId;
    if (myNoteId == null || myNoteId.isEmpty) {
      continue;
    }
    byNote
        .putIfAbsent(
          '${row.accountId}\u0000$myNoteId',
          () => <NotificationRow>[],
        )
        .add(row);
  }

  final groups = <NotificationNoteGroup>[];
  for (final noteRows in byNote.values) {
    noteRows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final myNote = myNoteFields(noteRows);
    var reactions = 0;
    var replies = 0;
    var quotes = 0;
    for (final row in noteRows) {
      switch (row.type) {
        case 'reaction':
          reactions++;
        case 'reply':
          replies++;
        case 'quote':
          quotes++;
      }
    }
    groups.add(
      NotificationNoteGroup(
        accountId: noteRows.first.accountId,
        myNoteId: noteRows.first.myNoteId!,
        rows: List<NotificationRow>.unmodifiable(noteRows),
        noteText: myNote.text,
        contentWarning: myNote.contentWarning,
        latestAt: noteRows.first.createdAt,
        reactionCount: reactions,
        replyCount: replies,
        quoteCount: quotes,
      ),
    );
  }

  groups.sort((a, b) => b.latestAt.compareTo(a.latestAt));
  return List<NotificationNoteGroup>.unmodifiable(groups);
}

/// 自分のノートの本文と CW を payload から取り出す。
///
/// `reaction` の payload の `note` はリアクションされた自分のノートそのもの
/// （design §2.2）。`reply` / `quote` の `note` は子ノートなので、まず
/// リアクションの行を見る。リアクションが無いノートでは、保存されている
/// payload の `note.text` にフォールバックする。CW はどの行にあっても拾う
/// （同じノートでも payload によって有無が揃わないことがある）。
({String? text, String? contentWarning}) myNoteFields(
  Iterable<NotificationRow> rows,
) {
  final ordered = <NotificationRow>[
    for (final row in rows)
      if (row.type == 'reaction') row,
    for (final row in rows)
      if (row.type != 'reaction') row,
  ];
  String? text;
  String? contentWarning;
  for (final row in ordered) {
    final note = notificationPayload(row)?['note'];
    if (note is! Map) {
      continue;
    }
    text ??= notificationString(note['text']);
    contentWarning ??= notificationString(note['cw']);
    if (text != null && contentWarning != null) {
      break;
    }
  }
  return (text: text, contentWarning: contentWarning);
}

/// 返信・引用の 1 件。payload の `note` から本文と CW を読む。
({String? text, String? contentWarning}) notificationNote(NotificationRow row) {
  final note = notificationPayload(row)?['note'];
  if (note is! Map) {
    return (text: null, contentWarning: null);
  }
  return (
    text: notificationString(note['text']),
    contentWarning: notificationString(note['cw']),
  );
}

/// 相手のハンドル。`@user@host`。分からなければ null。
String? notificationHandle(NotificationRow row) {
  final user = notificationPayload(row)?['user'];
  if (user is! Map) {
    return null;
  }
  final username = notificationString(user['username']);
  if (username == null) {
    return null;
  }
  final host = notificationString(user['host']);
  return host == null ? '@$username' : '@$username@$host';
}

/// payload の相手（アイコン・表示名・ハンドル）。
///
/// 表示名は Misskey の `name`。空なら null（ハンドルだけ出す）。
({String handle, String? displayName, String? avatarUrl})? notificationActor(
  NotificationRow row,
) {
  final handle = notificationHandle(row);
  if (handle == null) {
    return null;
  }
  final user = notificationPayload(row)?['user'];
  if (user is! Map) {
    return (handle: handle, displayName: null, avatarUrl: null);
  }
  return (
    handle: handle,
    displayName: notificationString(user['name']),
    avatarUrl: notificationString(user['avatarUrl']),
  );
}

/// payload を 1 回来だけ解読する。壊れていれば null。
Map<String, dynamic>? notificationPayload(NotificationRow row) {
  try {
    final decoded = jsonDecode(row.payloadJson);
    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null;
  }
}

/// payload の `note.emojis` / `user.emojis` を集める。
///
/// リモートのカスタム絵文字は、インスタンスの一覧には無いことがある。
/// payload には「そのノート・そのユーザーで使われた絵文字」の URL が入るので、
/// これを優先すると解決できる（キーは `name` か `name@host`）。
Map<String, String> payloadEmojiUrls(Iterable<NotificationRow> rows) {
  final out = <String, String>{};
  for (final row in rows) {
    final payload = notificationPayload(row);
    if (payload == null) {
      continue;
    }
    for (final key in const ['note', 'user']) {
      final object = payload[key];
      if (object is! Map) {
        continue;
      }
      final emojis = object['emojis'];
      if (emojis is! Map) {
        continue;
      }
      emojis.forEach((name, url) {
        if (name is String && url is String && name.isNotEmpty) {
          out[name] = url;
        }
      });
    }
  }
  return out;
}

/// 空文字を null に落とす。payload の `""` を表示に使わないため。
String? notificationString(Object? value) {
  if (value is! String) {
    return null;
  }
  final text = value.trim();
  return text.isEmpty ? null : text;
}

/// 相対時刻。例: `たった今` / `12 分前` / `3 時間前` / `2 日前`。
///
/// 7 日を超えたら `MM/dd`。intl を増やさない。
String formatRelativeTime(int epochMillis, {DateTime? now}) {
  final at = DateTime.fromMillisecondsSinceEpoch(epochMillis);
  final diff = (now ?? DateTime.now()).difference(at);
  if (diff.inMinutes < 1) {
    return 'たった今';
  }
  if (diff.inHours < 1) {
    return '${diff.inMinutes} 分前';
  }
  if (diff.inDays < 1) {
    return '${diff.inHours} 時間前';
  }
  if (diff.inDays < 7) {
    return '${diff.inDays} 日前';
  }
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(at.month)}/${two(at.day)}';
}
