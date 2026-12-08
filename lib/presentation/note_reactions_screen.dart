import 'package:drift/drift.dart'
    show BooleanExpressionOperators, OrderingMode, OrderingTerm;
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/notification_inbox.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/reaction_service.dart';
import 'package:stowstacksend/domain/pending_reaction.dart';
import 'package:stowstacksend/domain/relation.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/compose_screen.dart';
import 'package:stowstacksend/presentation/notifications_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';
import 'package:stowstacksend/presentation/widgets/mfm_text.dart';
import 'package:stowstacksend/presentation/widgets/reaction_emoji.dart';
import 'package:stowstacksend/presentation/widgets/user_avatar.dart';
import 'package:stowstacksend/presentation/widgets/reaction_picker.dart';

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

  /// 表示中の通知 payload が持っている絵文字（リモートを含む）。
  Map<String, String> _payloadEmojiUrls() => payloadEmojiUrls([
    ..._interactions,
    ..._reactions.map((item) => item.row),
  ]);
  int _hiddenCount = 0;
  String? _myNoteText;
  String? _myNoteContentWarning;
  String? _error;

  /// このノートの保留中のリアクション（design §8.2）。1 ノート 1 行。
  PendingReactionRow? _pending;

  HomeController? get _home => widget.deps.home;

  ReactionService get _reactionService =>
      widget.deps.sync?.reactionService ?? ReactionService(db: widget.deps.db);

  bool get _wifiAvailable => widget.deps.sync?.wifiAvailable ?? false;

  @override
  void initState() {
    super.initState();
    _load();
    _loadPending();
    widget.deps.sync?.addListener(_onSyncChanged);
  }

  @override
  void dispose() {
    widget.deps.sync?.removeListener(_onSyncChanged);
    super.dispose();
  }

  void _onSyncChanged() {
    _loadPending();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadPending() async {
    try {
      final row = await _reactionService.activeFor(
        widget.account.id,
        widget.myNoteId,
      );
      if (mounted) {
        setState(() => _pending = row);
      }
    } catch (_) {
      // 表示用の読み取り。失敗しても本文は出す。
    }
  }

  /// いま付いている（積んでいる）リアクション。`remove` 待ちなら null。
  String? get _pendingReaction {
    final row = _pending;
    if (row == null ||
        ReactionOperation.fromWire(row.operation) == ReactionOperation.remove) {
      return null;
    }
    final reaction = row.reaction;
    return (reaction == null || reaction.isEmpty) ? null : reaction;
  }

  bool _loadingEmojis = false;

  Future<void> _loadEmojis() async {
    final cache = widget.deps.emojis;
    if (cache == null || _loadingEmojis) {
      return;
    }
    _loadingEmojis = true;
    // リモートの絵文字（`name@host`）は、その host の一覧まで取りに行く。
    final urls = await cache.resolveForReactions(widget.account.host, [
      ..._reactions.map((item) => item.row.reaction),
      _pending?.reaction,
    ]);
    if (mounted) {
      setState(() => _emojiUrls = {...urls, ..._payloadEmojiUrls()});
    }
    _loadingEmojis = false;
  }

  /// ピッカーを開き、選ばれたリアクションを積む（design §8.2）。
  Future<void> _openPicker() async {
    final picked = await ReactionPicker.show(
      context,
      emojiUrls: _emojiUrls,
      selected: _pendingReaction,
    );
    if (picked == null || !mounted) {
      return;
    }
    await _submitReaction(picked);
  }

  /// 未反応なら add、別のものなら replace、同じものなら remove。
  Future<void> _submitReaction(String picked) async {
    final current = _pendingReaction;
    final ReactionOperation operation;
    if (current == null) {
      operation = ReactionOperation.add;
    } else if (current == picked) {
      operation = ReactionOperation.remove;
    } else {
      operation = ReactionOperation.replace;
    }

    final reaction = operation.requiresReaction ? picked : null;
    final sync = widget.deps.sync;
    if (sync != null) {
      await sync.enqueueReaction(
        accountId: widget.account.id,
        noteId: widget.myNoteId,
        operation: operation,
        reaction: reaction,
      );
    } else {
      await _reactionService.enqueue(
        accountId: widget.account.id,
        noteId: widget.myNoteId,
        operation: operation,
        reaction: reaction,
      );
    }
    await _loadPending();
  }

  /// 返信の下書きを作り、編集画面を開く（design §8.1）。
  ///
  /// 保存して戻ったら通知一覧へ戻る。編集をやめただけならこの画面に残る。
  Future<void> _reply() async {
    final home = _home;
    if (home == null) {
      return;
    }
    final draft = await home.createReplyDraft(widget.myNoteId);
    if (!mounted) {
      return;
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ComposeScreen(controller: home, draft: draft),
      ),
    );
    if (!mounted) {
      return;
    }
    if (saved == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _retry(PendingReactionRow row) async {
    final sync = widget.deps.sync;
    if (sync != null) {
      await sync.retryReaction(row.id);
    } else {
      await _reactionService.markQueued(row.id, resetAttempts: true);
    }
    await _loadPending();
  }

  Future<void> _cancel(PendingReactionRow row) async {
    final sync = widget.deps.sync;
    if (sync != null) {
      await sync.cancelReaction(row.id);
    } else {
      await _reactionService.cancel(row.id);
    }
    await _loadPending();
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
      // 一覧が揃ってから、リモート絵文字を足しに行く。
      await _loadEmojis();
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
        _MyNoteHeader(
          text: _myNoteText,
          contentWarning: _myNoteContentWarning,
          emojiUrls: _emojiUrls,
        ),
        _ReactionActions(
          onReact: _openPicker,
          onReply: _home == null ? null : _reply,
        ),
        if (_pending != null)
          _PendingReactionTile(
            row: _pending!,
            wifiAvailable: _wifiAvailable,
            emojiUrls: _emojiUrls,
            onRetry: () => _retry(_pending!),
            onCancel: () => _cancel(_pending!),
          ),
        if (_interactions.isNotEmpty) const _SectionHeader('返信・引用'),
        for (final row in _interactions)
          _InteractionTile(row: row, emojiUrls: _emojiUrls, now: now),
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
  const _MyNoteHeader({
    required this.text,
    required this.contentWarning,
    this.emojiUrls = const <String, String>{},
  });

  final String? text;
  final String? contentWarning;
  final Map<String, String> emojiUrls;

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
          MfmText(
            text: text ?? '(本文なし)',
            emojiUrls: emojiUrls,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReactionActions extends StatelessWidget {
  const _ReactionActions({required this.onReact, required this.onReply});

  final VoidCallback onReact;
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s2,
        AppSpace.s1,
        AppSpace.s4,
        AppSpace.s1,
      ),
      child: Row(
        children: [
          TextButton.icon(
            key: const Key('note-reaction-button'),
            onPressed: onReact,
            icon: const Icon(Icons.add_reaction_outlined, size: 20),
            label: const Text('リアクション'),
          ),
          const SizedBox(width: AppSpace.s1),
          TextButton.icon(
            key: const Key('note-reply-button'),
            onPressed: onReply,
            icon: const Icon(Icons.reply_outlined, size: 20),
            label: const Text('返信'),
          ),
        ],
      ),
    );
  }
}

/// 保留中のリアクションの状態（design §8.2）。
String reactionPendingLabel(
  PendingReactionRow row, {
  required bool wifiAvailable,
}) {
  final state = PendingReactionState.fromWire(row.state);
  final removing =
      ReactionOperation.fromWire(row.operation) == ReactionOperation.remove;
  switch (state) {
    case PendingReactionState.queued:
      if (removing) {
        return wifiAvailable ? '解除待ち（送信待ち）' : '解除待ち（Wi-Fi 待ち）';
      }
      return wifiAvailable ? '送信待ち' : 'Wi-Fi 待ち';
    case PendingReactionState.sending:
      return removing ? '解除中' : '送信中';
    case PendingReactionState.failed:
      return removing ? '解除できませんでした' : '失敗';
    case PendingReactionState.blocked:
      return '要再認証';
    case PendingReactionState.sent:
      return removing ? '解除済み' : '送信済み';
    case PendingReactionState.canceled:
      return '取り消し';
  }
}

/// このノートに積んでいるリアクション 1 件。失敗なら再試行・取り消しを出す。
class _PendingReactionTile extends StatelessWidget {
  const _PendingReactionTile({
    required this.row,
    required this.wifiAvailable,
    required this.onRetry,
    required this.onCancel,
    this.emojiUrls = const <String, String>{},
  });

  final PendingReactionRow row;
  final bool wifiAvailable;
  final Map<String, String> emojiUrls;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = PendingReactionState.fromWire(row.state);
    final removing =
        ReactionOperation.fromWire(row.operation) == ReactionOperation.remove;
    final actionable =
        state == PendingReactionState.failed ||
        state == PendingReactionState.blocked;
    final reaction = row.reaction;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpace.s4,
        vertical: AppSpace.s2,
      ),
      padding: const EdgeInsets.all(AppSpace.s3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            removing ? 'リアクションの解除' : 'リアクション',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpace.s1),
          Row(
            children: [
              if (reaction != null && reaction.isNotEmpty) ...[
                ReactionEmoji(reaction: reaction, urls: emojiUrls, size: 24),
                const SizedBox(width: AppSpace.s2),
              ],
              Flexible(
                child: Text(
                  reactionPendingLabel(row, wifiAvailable: wifiAvailable),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: actionable ? AppColors.danger : AppColors.foreground,
                  ),
                ),
              ),
            ],
          ),
          if (actionable)
            Row(
              children: [
                TextButton(
                  key: const Key('reaction-retry'),
                  onPressed: onRetry,
                  child: const Text('再試行'),
                ),
                TextButton(
                  key: const Key('reaction-cancel'),
                  onPressed: onCancel,
                  child: const Text('取り消し'),
                ),
              ],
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
  const _InteractionTile({
    required this.row,
    this.emojiUrls = const <String, String>{},
    this.now,
  });

  final NotificationRow row;
  final Map<String, String> emojiUrls;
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
          MfmText(
            text: note.text == null ? '（本文なし）' : '「${note.text}」',
            emojiUrls: emojiUrls,
            maxLines: 3,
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
    final actor = notificationActor(row);
    final handle = actor?.handle ?? '@?';
    final displayName = actor?.displayName;
    final label = item.relationLabel;
    final tail = StringBuffer(' ・ ')
      ..write(formatRelativeTime(row.createdAt, now: now));
    if (label != null) {
      tail.write(' ・ $label');
    }
    final followUp = _followUpLine();
    return ListTile(
      leading: UserAvatar(
        key: ValueKey<String>('reaction-avatar-${row.id}'),
        name: handle.replaceFirst('@', '').split('@').first,
        url: actor?.avatarUrl,
      ),
      title: Row(
        children: [
          Flexible(child: Text(handle, overflow: TextOverflow.ellipsis)),
          if (displayName != null) ...[
            const SizedBox(width: AppSpace.s2),
            Flexible(
              child: Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReactionEmoji(reaction: row.reaction, urls: emojiUrls, size: 28),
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
