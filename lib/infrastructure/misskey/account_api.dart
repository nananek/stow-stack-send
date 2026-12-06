import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// `i` が返す自分の情報のうち、アカウント一覧に要る分だけ。
///
/// `misskey_dart` の `MeDetailed` は全フィールドが揃っていないと parse に
/// 失敗する。実サーバーの応答は揃っているが、こちらの都合で必要な 4 つだけ
/// 読めば足りるので、ここでは自前の型にする。
class MisskeyMe {
  const MisskeyMe({
    required this.id,
    required this.username,
    this.name,
    this.avatarUrl,
  });

  factory MisskeyMe.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final username = json['username'];
    if (id is! String || username is! String) {
      throw const FormatException('i returned an unexpected user');
    }
    final name = json['name'];
    final avatarUrl = json['avatarUrl'];
    return MisskeyMe(
      id: id,
      username: username,
      name: name is String ? name : null,
      avatarUrl: avatarUrl is String ? avatarUrl : null,
    );
  }

  final String id;
  final String username;
  final String? name;
  final String? avatarUrl;
}

/// `i` など、自分のアカウント情報を読む API。
///
/// `misskey_dart` の `Misskey` は LogInterceptor がトークンと本文を出力する
/// ので、通信用の Dio は自前で持つ（インターセプタを付けない）。
class MisskeyAccountApi {
  MisskeyAccountApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  Future<MisskeyMe> me(Uri base, String token) async {
    final response = await _dio.postUri<Map<String, dynamic>>(
      apiUri(base, ['api', 'i']),
      data: <String, dynamic>{'i': token},
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('i returned an empty body');
    }
    return MisskeyMe.fromJson(data);
  }
}
