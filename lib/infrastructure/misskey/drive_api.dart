import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_error.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/note_api.dart' show SendFailure;

/// `drive/files/create` が失敗したときの型。
class DriveUploadException implements SendFailure {
  const DriveUploadException({
    this.statusCode,
    this.code,
    required this.message,
    this.retryable,
  });

  /// 5xx とファイル入力を読めなかった場合のコード。
  const DriveUploadException.local(this.message)
    : statusCode = null,
      code = 'DRIVE_LOCAL',
      retryable = false;

  @override
  final int? statusCode;

  @override
  final String? code;

  @override
  final String message;

  final bool? retryable;

  @override
  bool get isAuth => statusCode == 401 || statusCode == 403;

  @override
  bool get isRetryable {
    final explicit = retryable;
    if (explicit != null) {
      return explicit;
    }
    final status = statusCode;
    if (status == null) {
      return true;
    }
    return status == 429 || status >= 500;
  }

  @override
  String toString() => 'DriveUploadException($statusCode $code): $message';
}

/// 1 枚を Drive へ上げる口（design §3.4 / §11.3）。
abstract class DriveFileApi {
  /// 成功したら Drive のファイル ID を返す。
  ///
  /// [alt] は Misskey の `comment`（画像の説明）に入れる。
  Future<String> uploadFile({
    required Uri base,
    required String token,
    required String path,
    required String mime,
    bool isSensitive = false,
    String? alt,
  });
}

/// 自前の Dio ラッパー。`LogInterceptor` は付けない（トークンを出すため）。
class MisskeyDriveApi implements DriveFileApi {
  MisskeyDriveApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  @override
  Future<String> uploadFile({
    required Uri base,
    required String token,
    required String path,
    required String mime,
    bool isSensitive = false,
    String? alt,
  }) async {
    final trimmedAlt = alt?.trim();
    final FormData form;
    try {
      form = FormData.fromMap(<String, dynamic>{
        'i': token,
        'file': await MultipartFile.fromFile(
          path,
          filename: _fileName(path),
          contentType: DioMediaType.parse(mime),
        ),
        if (isSensitive) 'isSensitive': true,
        if (trimmedAlt != null && trimmedAlt.isNotEmpty) 'comment': trimmedAlt,
      });
    } on Object catch (e) {
      // 選んだあとに消された、読めない形式、など。上げ直しても直らない。
      throw DriveUploadException.local('画像を読めませんでした: $e');
    }

    final Response<dynamic> response;
    try {
      response = await _dio.postUri<dynamic>(
        apiUri(base, ['api', 'drive', 'files', 'create']),
        data: form,
        options: Options(
          validateStatus: (_) => true,
          // 写真は 1 枚で数 MB になる。既定の 15 秒では足りない。
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );
    } on DioException catch (e) {
      throw DriveUploadException(message: describeDioError(e));
    }

    final error = ApiErrorBody.fromResponse(
      response,
      label: 'drive/files/create',
    );
    if (!error.isSuccess) {
      throw DriveUploadException(
        statusCode: error.statusCode,
        code: error.code,
        message: error.message,
      );
    }

    final data = response.data;
    final id = data is Map ? data['id'] : null;
    if (id is! String || id.isEmpty) {
      // 200 なのに ID が読めない。上げ直すと孤立ファイルが増えるだけなので、
      // ここは再試行しない（design §3.5 の at-least-once と同じ考え方）。
      throw const DriveUploadException(
        message: 'drive/files/create の応答に id がありません',
        retryable: false,
      );
    }
    return id;
  }

  String _fileName(String path) {
    final slash = path.lastIndexOf('/');
    final name = slash >= 0 ? path.substring(slash + 1) : path;
    return name.isEmpty ? 'image.jpg' : name;
  }
}
