import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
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
    unawaited((widget.authorizationLauncher ?? _openAuthorization)(url));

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

  AccountService get _service => widget.service;

  Future<void> _openAuthorization(Uri url) async {
    try {
      await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: MiAuthClient.callbackScheme,
      );
    } catch (_) {
      // ブラウザが無い場合や、承認せずに戻った場合はポーリング側で拾う。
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
              const Text('ブラウザで承認してください', textAlign: TextAlign.center),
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
