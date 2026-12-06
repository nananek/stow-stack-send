import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/accounts_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/add_account_screen.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({
    super.key,
    required this.controller,
    required this.miAuth,
    this.authorizationLauncher,
  });

  final AccountsController controller;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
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

  Future<void> _addAccount() async {
    final account = await Navigator.of(context).push<AccountRow>(
      MaterialPageRoute(
        builder: (_) => AddAccountScreen(
          service: widget.controller.service,
          miAuth: widget.miAuth,
          authorizationLauncher: widget.authorizationLauncher,
        ),
      ),
    );
    if (account != null && mounted) {
      await widget.controller.load();
    }
  }

  Future<void> _confirmRemove(AccountRow account) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('@${account.username}@${account.host}'),
        content: const Text('このアカウントを削除しますか。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('削除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.remove(account.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      appBar: AppBar(title: const Text('アカウント')),
      floatingActionButton: controller.loading || controller.accounts.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: _addAccount,
              tooltip: 'アカウントを追加',
              child: const Icon(Icons.add),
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
    if (controller.accounts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('アカウントがありません'),
            const SizedBox(height: 16),
            FilledButton(onPressed: _addAccount, child: const Text('アカウントを追加')),
          ],
        ),
      );
    }
    return ListView.separated(
      itemCount: controller.accounts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final account = controller.accounts[index];
        return ListTile(
          leading: _Avatar(account: account),
          title: Text('@${account.username}@${account.host}'),
          subtitle: account.displayName == null
              ? null
              : Text(account.displayName!),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'remove') {
                _confirmRemove(account);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'remove', child: Text('削除')),
            ],
          ),
        );
      },
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.account});

  final AccountRow account;

  @override
  Widget build(BuildContext context) {
    final fallback = account.username.isEmpty
        ? '?'
        : account.username.substring(0, 1).toUpperCase();
    return CircleAvatar(child: Text(fallback));
  }
}
