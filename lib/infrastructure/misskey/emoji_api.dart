import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// インスタンスのカスタム絵文字一覧（`emojis`）。
///
/// リアクションの `:name:` を画像にするために使う。認証は要らない。
class EmojiApi {
  EmojiApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  /// name → url。取得できなければ空。
  Future<Map<String, String>> fetch(Uri base) async {
    final response = await _dio.postUri<Map<String, dynamic>>(
      apiUri(base, ['api', 'emojis']),
      data: const <String, dynamic>{},
    );
    final list = response.data?['emojis'];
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
      if (name is String && url is String && name.isNotEmpty) {
        out[name] = url;
      }
    }
    return out;
  }
}
