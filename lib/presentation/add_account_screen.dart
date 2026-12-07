import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/miauth_client.dart';

class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({
    super.key,
    required this.service,
    required this.miAuth,
    this.authorizationLauncher,
  });

  final AccountService service;
  final MiAuthClient miAuth;

  /// 承認ページを開く手段。テストからは差し替える（実機では Custom Tabs）。
  final Future<void> Function(Uri url)? authorizationLauncher;

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  static const _pollInterval = Duration(seconds: 2);
  static const _timeout = Duration(minutes: 3);

  final _hostController = TextEditingController();
  bool _busy = false;
  String? _error;

  /// 一時的な失敗（回線断・5xx）の理由。ポーリングを続けながら覚えておく。
  String? _transientError;

  @override
  void dispose() {
    _hostController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final base = parseInstanceUri(
      _hostController.text,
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
    unawaited(
      (widget.authorizationLauncher ?? widget.miAuth.openAuthorization)(url),
    );

    final deadline = DateTime.now().add(_timeout);
    while (mounted && DateTime.now().isBefore(deadline)) {
      try {
        final account = await _service.addViaMiAuth(
          base: base,
          session: session,
        );
        if (!mounted) {
          return;
        }
        Navigator.of(context).pop(account);
        return;
      } on MiAuthPendingException {
        await Future<void>.delayed(_pollInterval);
      } on DioException catch (e) {
        // 応答が無い・5xx・429 は、回線（VPN の張り直しなど）で一時的に
        // 落ちることがある。諦めずに期限まで待つ。4xx は設定の誤りなので止める。
        final status = e.response?.statusCode;
        final transient = status == null || status == 429 || status >= 500;
        if (transient) {
          if (mounted) {
            setState(() => _transientError = _describe(e));
          }
          await Future<void>.delayed(_pollInterval);
          continue;
        }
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
        _error = _transientError == null
            ? '承認を確認できませんでした'
            : '承認を確認できませんでした（$_transientError）';
      });
    }
  }

  AccountService get _service => widget.service;

  /// 承認と問い合わせに使うホスト。取り違えに気づけるよう画面に出す。
  String _resolvedHost() {
    final base = parseInstanceUri(
      _hostController.text,
      allowInsecureLocal: kDebugMode,
    );
    return base == null ? '' : instanceAuthority(base);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('アカウントを追加')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _hostController,
              autofocus: true,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              autocorrect: false,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) {
                if (!_busy) {
                  _start();
                }
              },
              decoration: const InputDecoration(
                labelText: 'インスタンス',
                hintText: 'misskey.io',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _start,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('MiAuth で承認'),
            ),
            if (_busy) ...[
              const SizedBox(height: 16),
              Text(
                'ブラウザで承認してください\n${_resolvedHost()}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_transientError != null) ...[
                const SizedBox(height: 8),
                Text(
                  '接続を待っています（$_transientError）',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
