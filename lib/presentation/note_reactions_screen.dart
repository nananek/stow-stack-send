import 'package:drift/drift.dart'
    show BooleanExpressionOperators, OrderingMode, OrderingTerm;
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/notification_inbox.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/domain/relation.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/notifications_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';
import 'package:stowstacksend/presentation/widgets/reaction_emoji.dart';

/// 1 つの自分のノートへの反応をまとめて見る画面（design §6.5）。
///
/// 上に自分のノート、その下に返信・引用、リアクションの順。表示ポリシーで
/// 伏せたリアクションは件数だけを「ほか N 件は非表示」と出す（design §6.3）。
class NoteReactionsScreen extends StatefulWidget {
  const NoteReactionsScreen({
    super.key,
    required this.deps,
    required this.account,
    required this.myNoteId,
  });

  final NotificationScreenDeps deps;
  final AccountRow account;
  final String myNoteId;

  @override
  State<NoteReactionsScreen> createState() => _NoteReactionsScreenState();
}

/// 表示してよいリアクション 1 件。後追いプローブの追記も一緒に持つ。
class _ReactionItem {
  const _ReactionItem({
    required this.row,
    this.relationLabel,
    this.followUpText,
    this.followUpAt,
    this.followUpSearched = false,
  });

  final NotificationRow row;
  final String? relationLabel;
  final String? followUpText;
  final int? followUpAt;
  final bool followUpSearched;
}

class _NoteReactionsScreenState extends State<NoteReactionsScreen> {
  List<NotificationRow>? _rows;
  List<NotificationRow> _interactions = const [];
  List<_ReactionItem> _reactions = const [];
  Map<String, String> _emojiUrls = const {};
  int _hiddenCount = 0;
  String? _myNoteText;
  String? _myNoteContentWarning;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _loadEmojis();
  }

  Future<void> _loadEmojis() async {
    final cache = widget.deps.emojis;
    if (cache == null) {
      return;
    }
    final urls = await cache.resolve(widget.account.host);
    if (mounted) {
      setState(() => _emojiUrls = urls);
    }
  }

  Future<void> _load() async {
    try {
      final db = widget.deps.db;
      final rows =
          await (db.select(db.notifications)
                ..where(
                  (t) =>
                      t.accountId.equals(widget.account.id) &
                      t.myNoteId.equals(widget.myNoteId),
                )
                ..orderBy([
                  (t) => OrderingTerm(
                    expression: t.createdAt,
                    mode: OrderingMode.desc,
                  ),
                ]))
              .get();

      final myNote = myNoteFields(rows);
      final reactions = [
        for (final row in rows)
          if (row.type == 'reaction') row,
      ];

      // 表示ポリシーはキャッシュだけを見る（画面を開くために通信しない）。
      final resolved = await _resolveRelations(reactions);
      final policy =
          await widget.deps.settings?.reactionDisplayPolicy() ??
          ReactionDisplayPolicy.mutual;
      final filtered = filterReactions<NotificationRow>(
        policy: policy,
        items: reactions,
        actorIdOf: (row) => row.userId,
        relationOf: (userId) => resolved[userId],
      );
      final probed = widget.deps.followUps?.resultFor(
        widget.account.id,
        widget.myNoteId,
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _rows = rows;
        _myNoteText = myNote.text;
        _myNoteContentWarning = myNote.contentWarning;
        _interactions = [
          for (final row in rows)
            if (row.type == 'reply' || row.type == 'quote') row,
        ];
        _reactions = [
          for (final row in filtered.visible)
            _ReactionItem(
              row: row,
              relationLabel: relationLabel(
                row.userId == null ? null : resolved[row.userId],
              ),
              followUpText: probed?.hitFor(row.userId)?.text,
              followUpAt: probed?.hitFor(row.userId)?.createdAt,
              followUpSearched: probed?.searchedFor(row.userId) ?? false,
            ),
        ];
        _hiddenCount = filtered.hiddenCount;
        _error = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _error = e.toString());
    }
  }

  Future<Map<String, RelationSnapshot>> _resolveRelations(
    List<NotificationRow> reactions,
  ) async {
    final relations = widget.deps.relations;
    if (relations == null) {
      return <String, RelationSnapshot>{};
    }
    return relations.resolve(
      account: widget.account,
      userIds: [
        for (final row in reactions)
          if (row.userId != null) row.userId!,
      ],
      allowNetwork: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('反応')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s6),
          child: Text(error, textAlign: TextAlign.center),
        ),
      );
    }
    final rows = _rows;
    if (rows == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final now = widget.deps.now?.call();
    final hasAnything =
        _interactions.isNotEmpty || _reactions.isNotEmpty || _hiddenCount > 0;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        _MyNoteHeader(text: _myNoteText, contentWarning: _myNoteContentWarning),
        if (_interactions.isNotEmpty) const _SectionHeader('返信・引用'),
        for (final row in _interactions) _InteractionTile(row: row, now: now),
        if (_reactions.isNotEmpty || _hiddenCount > 0)
          const _SectionHeader('リアクション'),
        for (final item in _reactions)
          _ReactionTile(item: item, emojiUrls: _emojiUrls, now: now),
        if (_hiddenCount > 0)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s4,
              vertical: AppSpace.s2,
            ),
            child: Text(
              'ほか $_hiddenCount 件は非表示',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.muted),
            ),
          ),
        if (!hasAnything)
          const Padding(
            padding: EdgeInsets.all(AppSpace.s6),
            child: Text('反応はまだありません', textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

/// 上に置く自分のノート。本文と CW は payload から（design §6.5）。
class _MyNoteHeader extends StatelessWidget {
  const _MyNoteHeader({required this.text, required this.contentWarning});

  final String? text;
  final String? contentWarning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cw = contentWarning;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surfaceWarm,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.all(AppSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cw != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              child: Text(
                'CW: $cw',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ),
          Text(
            text ?? '(本文なし)',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s6,
        AppSpace.s4,
        AppSpace.s2,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: AppColors.muted),
      ),
    );
  }
}

/// 返信・引用の 1 件。本文の抜粋と時刻。
class _InteractionTile extends StatelessWidget {
  const _InteractionTile({required this.row, this.now});

  final NotificationRow row;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = notificationNote(row);
    final handle = notificationHandle(row) ?? '@?';
    final mark = row.type == 'reply' ? '↩' : '❝';
    final cw = note.contentWarning;
    return ListTile(
      title: Text('$mark $handle'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cw != null)
            Text(
              'CW: $cw',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.muted,
              ),
            ),
          Text(
            note.text == null ? '（本文なし）' : '「${note.text}」',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            formatRelativeTime(row.createdAt, now: now),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      isThreeLine: true,
    );
  }
}

/// リアクションの 1 件。絵文字と時刻、後追いが取れていれば追記。
class _ReactionTile extends StatelessWidget {
  const _ReactionTile({
    required this.item,
    this.emojiUrls = const <String, String>{},
    this.now,
  });

  final _ReactionItem item;
  final Map<String, String> emojiUrls;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = item.row;
    final handle = notificationHandle(row) ?? '@?';
    final label = item.relationLabel;
    final tail = StringBuffer(' ・ ')
      ..write(formatRelativeTime(row.createdAt, now: now));
    if (label != null) {
      tail.write(' ・ $label');
    }
    final followUp = _followUpLine();
    return ListTile(
      title: Text(handle),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReactionEmoji(reaction: row.reaction, urls: emojiUrls),
              Flexible(child: Text(tail.toString())),
            ],
          ),
          if (followUp != null)
            Text(
              followUp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.muted,
              ),
            ),
        ],
      ),
    );
  }

  /// プローブを走らせたときだけ追記を出す（design §6.5）。
  String? _followUpLine() {
    if (!item.followUpSearched) {
      return null;
    }
    final text = item.followUpText;
    if (text == null) {
      return '・追記なし';
    }
    final at = item.followUpAt;
    if (at == null) {
      return '→ 「$text」';
    }
    final minutes = ((at - item.row.createdAt) / Duration.millisecondsPerMinute)
        .round();
    final later = minutes < 0 ? 0 : minutes;
    return '→ 「$text」（$later 分後）';
  }
}
