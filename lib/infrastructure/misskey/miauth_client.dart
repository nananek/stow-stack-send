import 'package:dio/dio.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:uuid/uuid.dart';

/// MiAuth の開始と、承認後のトークン取得。
///
/// `misskey_dart` の [MisskeyServer.checkMiAuthToken] は使わない。
/// あちらは Dio の LogInterceptor がトークンと本文をログに出すため。
class MiAuthClient {
  MiAuthClient({Dio? dio}) : _dio = dio ?? defaultDio();

  static const appName = 'Stow Stack Send';

  /// Custom Tabs から戻るための callback。
  static const callbackUrl = 'work.chromoly.stowstacksend://miauth';

  /// 要求するスコープ。`write:account` は下書きを端末に置くので要らない。
  static const scopes = <String>[
    'read:account',
    'write:notes',
    'write:drive',
    'read:notifications',
    'write:reactions',
  ];

  /// callback の scheme。AndroidManifest の intent-filter と一致させる。
  static const callbackScheme = 'work.chromoly.stowstacksend';

  final Dio _dio;

  /// 1 回きりの session を作る。使い回さない。
  String newSession() => const Uuid().v4();

  Uri authorizationUri(Uri base, String session) {
    final prefix = base.pathSegments.where((s) => s.isNotEmpty);
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      pathSegments: [...prefix, 'miauth', session],
      queryParameters: {
        'name': appName,
        'callback': callbackUrl,
        'permission': scopes.join(','),
      },
    );
  }

  /// Custom Tabs で承認ページを開く。閉じられたら戻る（結果は [check] で拾う）。
  ///
  /// ブラウザが無い・承認せずに戻った場合も、ここでは投げない。
  Future<void> openAuthorization(Uri url) async {
    try {
      await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: callbackScheme,
      );
    } catch (_) {
      // ポーリング側で拾う。
    }
  }

  /// 承認済みならトークン、まだなら null。
  Future<String?> check(Uri base, String session) async {
    final Response<dynamic> response;
    try {
      response = await _dio.postUri<dynamic>(
        apiUri(base, ['api', 'miauth', session, 'check']),
        // Misskey は content-type: application/json で空ボディを 400 にする。
        data: const <String, dynamic>{},
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }

    final data = response.data;
    if (data is! Map) {
      return null;
    }
    if (data['ok'] != true) {
      return null;
    }
    final token = data['token'];
    return token is String && token.isNotEmpty ? token : null;
  }
}
