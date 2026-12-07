import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// インスタンスのカスタム絵文字一覧（`emojis`）。
///
/// リアクションの `:name:` を画像にするために使う。認証は要らない。
class EmojiApi {
  EmojiApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  /// name → url。取得できなければ空。
  Future<Map<String, String>> fetch(Uri base, {String? token}) async {
    final response = await _dio.postUri<Map<String, dynamic>>(
      apiUri(base, ['api', 'emojis']),
      data: const <String, dynamic>{},
      options: token == null
          ? null
          : Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return parseResponse(response.data ?? const {});
  }

  /// `emojis` の応答を短縮名 → URL に直す。
  ///
  /// リモートの絵文字は `name@host` で反応に現れるので、キーもそうする。
  static Map<String, String> parseResponse(Map<String, dynamic> data) {
    final list = data['emojis'];
    if (list is! List) {
      return const {};
    }
    final out = <String, String>{};
    for (final item in list) {
      if (item is! Map) {
        continue;
      }
      final name = item['name'];
      final url = item['url'];
      if (name is! String || url is! String || name.isEmpty) {
        continue;
      }
      // リモートの絵文字は `name@host` の短縮名で使われる。
      final host = item['host'];
      out[host is String && host.isNotEmpty ? '$name@$host' : name] = url;
    }
    return out;
  }
}
