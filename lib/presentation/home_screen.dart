import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/accounts_screen.dart';
import 'package:stowstacksend/presentation/compose_screen.dart';
import 'package:stowstacksend/presentation/notifications_screen.dart';
import 'package:stowstacksend/presentation/settings_screen.dart';
import 'package:stowstacksend/presentation/widgets/account_avatar.dart';
import 'package:stowstacksend/application/timeline_controller.dart';
import 'package:stowstacksend/presentation/timeline_screen.dart';
import 'package:stowstacksend/presentation/widgets/media_thumb.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.miAuth,
    this.authorizationLauncher,
    this.notificationDeps,
  });

  final HomeController controller;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  /// 通知一覧・詳細の依存。未指定なら DB だけを渡す（設定・関係は既定）。
  final NotificationScreenDeps? notificationDeps;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    widget.controller.load();
    // 回線の現在値を確認し、復帰の待ち受けを始める（design §11.2）。
    widget.controller.startSync();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openAccounts() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AccountsScreen(
          service: widget.controller.accountService,
          drafts: widget.controller.draftService,
          miAuth: widget.miAuth,
          authorizationLauncher: widget.authorizationLauncher,
        ),
      ),
    );
    if (mounted) {
      await widget.controller.load();
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  NotificationScreenDeps get _notificationDeps {
    final provided = widget.notificationDeps;
    if (provided == null) {
      return NotificationScreenDeps(
        db: widget.controller.accountService.db,
        sync: widget.controller.sync,
        home: widget.controller,
      );
    }
    return provided.copyWith(
      sync: widget.controller.sync,
      home: widget.controller,
    );
  }

  /// 自分のノート（サーバー上）を見る。
  Future<void> _openTimeline() async {
    final account = widget.controller.current;
    if (account == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimelineScreen(
          controller: TimelineController(
            account: account,
            tokens: widget.controller.accountService.tokens,
            allowInsecureLocal: kDebugMode,
          ),
          emojis: widget.controller.emojiCache,
        ),
      ),
    );
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(deps: _notificationDeps),
      ),
    );
    if (mounted) {
      await widget.controller.refreshNotificationBadge();
    }
  }

  Future<void> _compose({DraftRow? draft}) async {
    if (widget.controller.current == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ComposeScreen(
          controller: widget.controller,
          draft: draft,
          onSwitchAccount: _switchAccount,
        ),
      ),
    );
  }

  Future<void> _switchAccount() async {
    final accounts = widget.controller.accounts;
    final current = widget.controller.current;
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final account in accounts)
              ListTile(
                leading: AccountAvatar(account: account),
                title: Text('@${account.username}@${account.host}'),
                trailing: account.id == current?.id
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  Navigator.of(context).pop();
                  widget.controller.selectAccount(account.id);
                },
              ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: const Text('アカウントを管理'),
              onTap: () {
                Navigator.of(context).pop();
                _openAccounts();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final current = controller.current;
    return Scaffold(
      appBar: AppBar(
        // 切り替えはアイコンそのものを押す。未設定なら既定のアイコンと案内。
        leading: current == null
            ? IconButton(
                onPressed: _openAccounts,
                tooltip: 'ここを押してログイン',
                icon: const Icon(Icons.person_outline, color: AppColors.muted),
              )
            : IconButton(
                onPressed: _switchAccount,
                tooltip: 'アカウントを切り替え',
                icon: AccountAvatar(account: current, radius: 16),
              ),
        title: current == null
            ? Text('ここを押してログイン…', style: TextStyle(color: AppColors.muted))
            : InkWell(
                onTap: _switchAccount,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 長いハンドル（@user@sub.example）でもはみ出さないように。
                    Flexible(
                      child: Text(
                        '@${current.username}@${current.host}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (controller.accounts.length > 1)
                      const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
        actions: [
          IconButton(
            key: const Key('open-timeline'),
            onPressed: current == null ? null : _openTimeline,
            tooltip: '自分のノート',
            icon: const Icon(Icons.article_outlined),
          ),
          IconButton(
            onPressed: _openNotifications,
            tooltip: '通知',
            icon: _NotificationBell(count: controller.unreadNotificationCount),
          ),
          IconButton(
            onPressed: _openSettings,
            tooltip: '設定',
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: current == null
          ? null
          : FloatingActionButton(
              onPressed: () => _compose(),
              tooltip: '書く',
              child: const Icon(Icons.edit_outlined),
            ),
      bottomNavigationBar: current == null
          ? null
          : DraftCountBanner(
              total: controller.draftCount,
              queued: controller.queuedCount,
              reactions: controller.reactionCount,
            ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final controller = widget.controller;
    if (controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(controller.error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (controller.current == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('アカウントがありません'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _openAccounts,
              child: const Text('アカウントを追加'),
            ),
          ],
        ),
      );
    }
    if (controller.drafts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('下書きがありません'),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => _compose(), child: const Text('書く')),
          ],
        ),
      );
    }
    return ListView.separated(
      // バナーが最後の行に重ならないよう、下に余白を足す。
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      itemCount: controller.drafts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final draft = controller.drafts[index];
        return _DraftRow(
          draft: draft,
          wifiAvailable: controller.wifiAvailable,
          onOpen: draftIsEditable(draft) ? () => _compose(draft: draft) : null,
          onSend: () => controller.sendDraft(draft.id),
          onDelete: () => controller.deleteDraft(draft.id),
        );
      },
    );
  }
}

/// `sent` は編集しない。`sending` 中はスナップショットを送っている（design §3.2）。
bool draftIsEditable(DraftRow draft) {
  final state = DraftState.fromWire(draft.state);
  return state != DraftState.sent && state != DraftState.sending;
}

/// 行の 1 行目。「送信待ち ・ 12/07 09:00 ・ 写真 2 枚」。
String draftStatusLine(DraftRow draft) {
  final state = DraftState.fromWire(draft.state);
  final photos = draftMediaCount(draft);
  final suffix = photos == 0 ? '' : ' ・ 写真 $photos 枚';
  return '${state.label} ・ ${formatDraftTime(draft.updatedAt)}$suffix';
}

/// 添えた写真の枚数。壊れた `mediaJson` は 0 枚として扱う。
int draftMediaCount(DraftRow draft) =>
    DraftMedia.decodeList(draft.mediaJson).length;

/// 行の 2 行目。待っている理由・失敗の理由を 1 行だけ。
///
/// Wi-Fi が無いときの `queued` は「Wi-Fi 待ち」。送信ボタンを押したのに
/// 何も起きない、と見えないようにするため。
String? draftDetailLine(
  DraftRow draft, {
  required bool wifiAvailable,
  DateTime? now,
}) {
  final state = DraftState.fromWire(draft.state);
  switch (state) {
    case DraftState.queued:
      if (!wifiAvailable) {
        return 'Wi-Fi 待ち';
      }
      final next = draft.nextAttemptAt;
      if (next != null &&
          next > (now ?? DateTime.now()).millisecondsSinceEpoch) {
        return '${formatDraftTime(next)} に再試行';
      }
      return null;
    case DraftState.blocked:
      return '再認証してください';
    case DraftState.failed:
      final message = draft.lastErrorMessage;
      return (message == null || message.isEmpty) ? '送信できませんでした' : message;
    case DraftState.local:
    case DraftState.sending:
    case DraftState.sent:
      return null;
  }
}

class _DraftRow extends StatelessWidget {
  const _DraftRow({
    required this.draft,
    required this.wifiAvailable,
    required this.onOpen,
    required this.onSend,
    required this.onDelete,
  });

  final DraftRow draft;
  final bool wifiAvailable;
  final VoidCallback? onOpen;
  final VoidCallback onSend;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final state = DraftState.fromWire(draft.state);
    final detail = draftDetailLine(draft, wifiAvailable: wifiAvailable);
    final canSend = state != DraftState.sent && state != DraftState.sending;
    final media = DraftMedia.decodeList(draft.mediaJson);
    return ListTile(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            draft.body.isEmpty ? '(本文なし)' : draft.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (media.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s1),
              child: Row(
                children: [
                  for (final item in media.take(4))
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpace.s1),
                      child: MediaThumb(
                        path: item.localPath,
                        size: 48,
                        alt: item.alt,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
      subtitle: Text(
        detail == null
            ? draftStatusLine(draft)
            : '${draftStatusLine(draft)}\n$detail',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: detail != null,
      onTap: onOpen,
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'send') {
            onSend();
          } else if (value == 'delete') {
            onDelete();
          }
        },
        itemBuilder: (context) => [
          if (canSend)
            PopupMenuItem(
              value: 'send',
              child: Text(
                state == DraftState.failed || state == DraftState.blocked
                    ? '再試行'
                    : '送信',
              ),
            ),
          const PopupMenuItem(value: 'delete', child: Text('削除')),
        ],
      ),
    );
  }
}

/// 未提示の件数を出すベル（design §6.1）。0 のときはバッジを出さない。
class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: AppColors.accent,
      textColor: AppColors.onAccent,
      label: Text(count > 99 ? '99+' : '$count'),
      child: const Icon(Icons.notifications_none),
    );
  }
}

/// 画面下に常設する件数のバナー（design §11.2）。
///
/// 送信待ちの下書きとリアクションをまとめて出す（design §8.2）。
class DraftCountBanner extends StatelessWidget {
  const DraftCountBanner({
    super.key,
    required this.total,
    required this.queued,
    this.reactions = 0,
  });

  final int total;
  final int queued;
  final int reactions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surfaceWarm,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s4,
        vertical: AppSpace.s3,
      ),
      child: SafeArea(
        top: false,
        child: Text(
          '下書き $total 件（送信待ち $queued）・リアクション $reactions 件',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.foreground),
        ),
      ),
    );
  }
}

/// `MM/dd HH:mm`。intl を増やさずに済ませる。
String formatDraftTime(int epochMillis) {
  final t = DateTime.fromMillisecondsSinceEpoch(epochMillis);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.month)}/${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}
