import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/account_edit_screen.dart';
import 'package:stowstacksend/presentation/add_account_screen.dart';
import 'package:stowstacksend/presentation/widgets/account_avatar.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({
    super.key,
    required this.service,
    required this.drafts,
    required this.miAuth,
    this.authorizationLauncher,
  });

  final AccountService service;
  final DraftService drafts;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  List<AccountRow> _accounts = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      // 表示名とアイコンの更新は後回し（失敗しても一覧は出す）。
      unawaited(_refreshProfiles());
      final accounts = await widget.service.accounts();
      if (!mounted) {
        return;
      }
      setState(() {
        _accounts = accounts;
        _error = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _refreshProfiles() async {
    try {
      if (await widget.service.refreshProfiles() && mounted) {
        final accounts = await widget.service.accounts();
        if (mounted) {
          setState(() => _accounts = accounts);
        }
      }
    } catch (_) {
      // オフラインでは何もしない。
    }
  }

  Future<void> _editAccount(AccountRow account) async {
    final removed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AccountEditScreen(
          account: account,
          service: widget.service,
          miAuth: widget.miAuth,
          authorizationLauncher: widget.authorizationLauncher,
        ),
      ),
    );
    if (removed == true) {
      if (mounted) {
        await _load();
      }
      return;
    }
    if (mounted) {
      await _load();
    }
  }

  Future<void> _addAccount() async {
    final account = await Navigator.of(context).push<AccountRow>(
      MaterialPageRoute(
        builder: (_) => AddAccountScreen(
          service: widget.service,
          miAuth: widget.miAuth,
          authorizationLauncher: widget.authorizationLauncher,
        ),
      ),
    );
    if (account != null && mounted) {
      await _load();
    }
  }

  Future<void> _confirmRemove(AccountRow account) async {
    final drafts = await widget.drafts.countFor(account.id);
    if (!mounted) {
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('@${account.username}@${account.host}'),
        content: Text(
          drafts == 0 ? 'このアカウントを削除しますか。' : 'このアカウントと、下書き $drafts 件を削除します。',
        ),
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
      await widget.service.remove(account.id);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('アカウント')),
      floatingActionButton: _loading || _accounts.isEmpty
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
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_accounts.isEmpty) {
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
      itemCount: _accounts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final account = _accounts[index];
        return ListTile(
          leading: AccountAvatar(account: account),
          title: Text('@${account.username}@${account.host}'),
          subtitle: account.displayName == null
              ? null
              : Text(account.displayName!),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (account.isPrimary) const Icon(Icons.check),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _editAccount(account);
                  } else if (value == 'remove') {
                    _confirmRemove(account);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('編集')),
                  PopupMenuItem(value: 'remove', child: Text('削除')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
