/// 通知の本文組み立て（design §6.5）。
///
/// 純粋関数だけ。DB も通信も触らない。返信・引用を先に、リアクションを後に
/// 並べ、それぞれ最大 [maxInteractions] / [maxReactions] 件まで出す。超過分と
/// 非表示にしたリアクションの件数は 1 行で添える。
///
/// 非表示が全件でも [NotificationText.hasAnything] は true になる。黙って
/// 消すと「反応が来なくなった」と誤解されるため（design §6.3）。
library;

/// ロック画面での見せ方。プラグインの型には依存しない。
enum NotificationPrivacy {
  /// 本文をそのまま出す。
  normal,

  /// CW 付き。ロック画面では CW だけを出す。
  cw,
}

/// 通知にまとめる 1 件の種類。
enum NotificationEventType {
  reply,
  quote,
  reaction;

  bool get isReplyOrQuote =>
      this == NotificationEventType.reply ||
      this == NotificationEventType.quote;
}

/// 本文に並べる 1 件。
///
/// 表示ポリシーの判定は済んでいる前提。リアクションだけが
/// [relationLabel] を持つ（例: `相互フォロー`）。
class NotificationEvent {
  const NotificationEvent({
    required this.type,
    this.actorHandle,
    this.text,
    this.contentWarning,
    this.createdAt,
    this.relationLabel,
  });

  const NotificationEvent.reply({
    String? actorHandle,
    String? text,
    String? contentWarning,
    int? createdAt,
  }) : this(
         type: NotificationEventType.reply,
         actorHandle: actorHandle,
         text: text,
         contentWarning: contentWarning,
         createdAt: createdAt,
       );

  const NotificationEvent.quote({
    String? actorHandle,
    String? text,
    String? contentWarning,
    int? createdAt,
  }) : this(
         type: NotificationEventType.quote,
         actorHandle: actorHandle,
         text: text,
         contentWarning: contentWarning,
         createdAt: createdAt,
       );

  const NotificationEvent.reaction({
    String? actorHandle,
    String? text,
    String? relationLabel,
    int? createdAt,
  }) : this(
         type: NotificationEventType.reaction,
         actorHandle: actorHandle,
         text: text,
         relationLabel: relationLabel,
         createdAt: createdAt,
       );

  final NotificationEventType type;

  /// `@user@host`。分からなければ null。
  final String? actorHandle;

  /// 返信・引用の本文、リアクションの絵文字。
  final String? text;

  /// この 1 件自体が CW 付きなら、その文言。本文は伏せる。
  final String? contentWarning;

  /// 通知の時刻（ms）。並べ替えには使わない（呼び出し側の順を保つ）。
  final int? createdAt;

  /// リアクションの相手との関係（`相互フォロー` など）。
  final String? relationLabel;
}

/// 組み立てた結果。
class NotificationText {
  const NotificationText({
    required this.title,
    required this.body,
    required this.lines,
    required this.privacy,
    required this.hiddenReactionCount,
    required this.visibleEventCount,
    this.contentWarning,
  });

  final String title;

  /// 通知に出す本文。CW 付きなら CW だけが入る。
  final String body;

  /// InboxStyle で並べる行。
  final List<String> lines;

  final NotificationPrivacy privacy;

  /// 表示ポリシーで伏せたリアクションの件数。
  final int hiddenReactionCount;

  /// 実際に本文へ出した件数（返信・引用・リアクションの合計）。
  final int visibleEventCount;

  /// CW の文言。CW が無ければ null。
  final String? contentWarning;

  /// 出したものが 1 件でもあるか。
  bool get hasVisibleEvents => visibleEventCount > 0;

  /// 通知を出す価値があるか。全件非表示でも、件数があれば true。
  bool get hasAnything => visibleEventCount > 0 || hiddenReactionCount > 0;

  bool get isEmpty => !hasAnything;
}

/// 返信・引用とリアクションをまとめて 1 通の本文にする（design §6.5）。
///
/// [events] の順は保つ。返信・引用だけを先に、リアクションを後に並べる。
/// [myNoteExcerpt] は自分のノートの抜粋（分かるときだけ）。[contentWarning]
/// が入っていれば、ロック画面向けに本文を CW だけへ差し替える。
NotificationText buildNotificationText({
  required Iterable<NotificationEvent> events,
  int hiddenReactionCount = 0,
  String? contentWarning,
  String? myNoteExcerpt,
  int maxInteractions = 3,
  int maxReactions = 3,
  int maxPreviewChars = 80,
}) {
  final all = events.toList(growable: false);
  final interactions = [
    for (final event in all)
      if (event.type == NotificationEventType.reply) event,
    for (final event in all)
      if (event.type == NotificationEventType.quote) event,
  ];
  final reactions = [
    for (final event in all)
      if (event.type == NotificationEventType.reaction) event,
  ];

  final hidden = hiddenReactionCount < 0 ? 0 : hiddenReactionCount;
  final total = interactions.length + reactions.length + hidden;
  final title = '$total 件の反応';

  if (total == 0) {
    return const NotificationText(
      title: '',
      body: '',
      lines: <String>[],
      privacy: NotificationPrivacy.normal,
      hiddenReactionCount: 0,
      visibleEventCount: 0,
    );
  }

  final cw = _nonEmpty(contentWarning);
  if (cw != null) {
    // ロック画面では本文を出さず CW だけ出す（design §6.5）。
    return NotificationText(
      title: title,
      body: cw,
      lines: <String>[cw],
      privacy: NotificationPrivacy.cw,
      hiddenReactionCount: hidden,
      visibleEventCount: interactions.length + reactions.length,
      contentWarning: cw,
    );
  }

  final lines = <String>[];

  final excerpt = _oneLine(myNoteExcerpt, maxPreviewChars);
  if (excerpt != null) {
    lines.add('「$excerpt」');
  }

  for (final event in interactions.take(maxInteractions)) {
    lines.add(_interactionLine(event, maxPreviewChars));
  }
  if (interactions.length > maxInteractions) {
    lines.add('ほか ${interactions.length - maxInteractions} 件');
  }

  for (final event in reactions.take(maxReactions)) {
    lines.add(_reactionLine(event, maxPreviewChars));
  }
  if (reactions.length > maxReactions) {
    lines.add('ほか ${reactions.length - maxReactions} 件');
  }

  if (hidden > 0) {
    lines.add('ほか $hidden 件のリアクションは非表示');
  }

  return NotificationText(
    title: title,
    body: lines.join('\n'),
    lines: List<String>.unmodifiable(lines),
    privacy: NotificationPrivacy.normal,
    hiddenReactionCount: hidden,
    visibleEventCount: interactions.length + reactions.length,
  );
}

String _interactionLine(NotificationEvent event, int maxChars) {
  final mark = event.type == NotificationEventType.reply ? '↩' : '❝';
  final handle = _handle(event.actorHandle);
  final cw = _nonEmpty(event.contentWarning);
  if (cw != null) {
    return '$mark $handle: （CW）';
  }
  final text = _oneLine(event.text, maxChars);
  return '$mark $handle: 「${text ?? '（本文なし）'}」';
}

String _reactionLine(NotificationEvent event, int maxChars) {
  final handle = _handle(event.actorHandle);
  final reaction = _oneLine(event.text, maxChars);
  final label = _nonEmpty(event.relationLabel);
  final head = reaction == null ? '♥ $handle' : '♥ $handle $reaction';
  return label == null ? head : '$head（$label）';
}

String _handle(String? value) {
  final handle = _nonEmpty(value);
  if (handle == null) {
    return '@?';
  }
  return handle.startsWith('@') ? handle : '@$handle';
}

String? _oneLine(String? value, int maxChars) {
  final text = value?.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text == null || text.isEmpty) {
    return null;
  }
  if (text.length <= maxChars) {
    return text;
  }
  return '${text.substring(0, maxChars)}…';
}

String? _nonEmpty(String? value) {
  final text = value?.trim();
  return (text == null || text.isEmpty) ? null : text;
}
