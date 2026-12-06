import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/accounts_screen.dart';
import 'package:stowstacksend/presentation/compose_screen.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.miAuth,
    this.authorizationLauncher,
  });

  final HomeController controller;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    widget.controller.load();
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

  Future<void> _compose({DraftRow? draft}) async {
    if (widget.controller.current == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ComposeScreen(controller: widget.controller, draft: draft),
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
                leading: CircleAvatar(
                  child: Text(
                    account.username.isEmpty
                        ? '?'
                        : account.username.substring(0, 1).toUpperCase(),
                  ),
                ),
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
        title: InkWell(
          onTap: controller.accounts.length > 1 ? _switchAccount : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                current == null
                    ? 'Stow Stack Send'
                    : '@${current.username}@${current.host}',
              ),
              if (controller.accounts.length > 1)
                const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        actions: [
          IconButton(
            onPressed: _openAccounts,
            tooltip: 'アカウント',
            icon: const Icon(Icons.manage_accounts_outlined),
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
      itemCount: controller.drafts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final draft = controller.drafts[index];
        final state = DraftState.fromWire(draft.state);
        return ListTile(
          title: Text(
            draft.body.isEmpty ? '(本文なし)' : draft.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${state.label} ・ ${formatDraftTime(draft.updatedAt)}',
          ),
          onTap: () => _compose(draft: draft),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                controller.deleteDraft(draft.id);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'delete', child: Text('削除')),
            ],
          ),
        );
      },
    );
  }
}

/// `MM/dd HH:mm`。intl を増やさずに済ませる。
String formatDraftTime(int epochMillis) {
  final t = DateTime.fromMillisecondsSinceEpoch(epochMillis);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.month)}/${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}
