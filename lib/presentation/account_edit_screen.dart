import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';
import 'package:stowstacksend/presentation/theme.dart';
import 'package:stowstacksend/presentation/widgets/account_avatar.dart';

/// アカウントを直す画面。
///
/// 直せるのはインスタンス（ホスト名の打ち間違いなど）。保存はせず、
/// 「再認証」で MiAuth を通し直したときに、同じ行のままトークンと
/// プロフィール（表示名・アイコン）を入れ替える。下書きは消えない。
class AccountEditScreen extends StatefulWidget {
  const AccountEditScreen({
    super.key,
    required this.account,
    required this.service,
    required this.miAuth,
    this.authorizationLauncher,
  });

  final AccountRow account;
  final AccountService service;
  final MiAuthClient miAuth;
  final Future<void> Function(Uri url)? authorizationLauncher;

  @override
  State<AccountEditScreen> createState() => _AccountEditScreenState();
}

class _AccountEditScreenState extends State<AccountEditScreen> {
  static const _pollInterval = Duration(seconds: 2);
  static const _timeout = Duration(minutes: 3);

  late final TextEditingController _host;
  bool _busy = false;
  String? _error;
  AccountRow? _saved;

  AccountRow get _account => _saved ?? widget.account;

  @override
  void initState() {
    super.initState();
    _host = TextEditingController(text: widget.account.host);
  }

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  Future<void> _relink() async {
    final base = parseInstanceUri(
      _host.text,
      allowInsecureLocal: kDebugMode,
    );
    if (base == null) {
      setState(() => _error = 'インスタンスのホスト名を入れてください');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final session = widget.miAuth.newSession();
    final url = widget.miAuth.authorizationUri(base, session);
    unawaited((widget.authorizationLauncher ?? _openAuthorization)(url));

    final deadline = DateTime.now().add(_timeout);
    while (mounted && DateTime.now().isBefore(deadline)) {
      try {
        final account = await widget.service.relinkViaMiAuth(
          accountId: _account.id,
          base: base,
          session: session,
        );
        if (!mounted) {
          return;
        }
        setState(() {
          _saved = account;
          _busy = false;
        });
        return;
      } on MiAuthPendingException {
        await Future<void>.delayed(_pollInterval);
      } on DioException catch (e) {
        if (!mounted) {
          return;
        }
        setState(() {
          _busy = false;
          _error = _describe(e);
        });
        return;
      } catch (e) {
        if (!mounted) {
          return;
        }
        setState(() {
          _busy = false;
          _error = e.toString();
        });
        return;
      }
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = '承認を確認できませんでした';
      });
    }
  }

  Future<void> _openAuthorization(Uri url) async {
    try {
      await widget.miAuth.openAuthorization(url);
    } catch (_) {
      // ブラウザが無い・承認せず戻った場合はポーリングで拾う。
    }
  }

  String _describe(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401 || status == 403) {
      return '認証に失敗しました（$status）';
    }
    if (status != null) {
      return 'サーバーが $status を返しました';
    }
    return 'インスタンスに接続できません';
  }

  Future<void> _remove() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('@${_account.username}@${_account.host}'),
        content: const Text('このアカウントを削除しますか。下書きも消えます。'),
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
    if (ok != true || !mounted) {
      return;
    }
    await widget.service.remove(_account.id);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = _account;
    return Scaffold(
      appBar: AppBar(title: const Text('アカウントを編集')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.s4),
        children: [
          Row(
            children: [
              AccountAvatar(account: account, radius: 28),
              const SizedBox(width: AppSpace.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '@${account.username}@${account.host}',
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (account.displayName != null)
                      Text(
                        account.displayName!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s6),
          TextField(
            controller: _host,
            enabled: !_busy,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'インスタンス',
              hintText: 'misskey.io',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpace.s4),
          FilledButton(
            onPressed: _busy ? null : _relink,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('再認証して更新'),
          ),
          if (_busy) ...[
            const SizedBox(height: AppSpace.s4),
            const Text('ブラウザで承認してください', textAlign: TextAlign.center),
          ],
          if (_error != null) ...[
            const SizedBox(height: AppSpace.s4),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpace.s6),
          OutlinedButton(
            onPressed: _busy ? null : _remove,
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('このアカウントを削除'),
          ),
        ],
      ),
    );
  }
}
