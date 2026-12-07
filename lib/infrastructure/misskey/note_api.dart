import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_error.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// 送信系 API の失敗。状態遷移は [isAuth] / [isRetryable] だけで決める。
///
/// - [isAuth]: 401/403。アカウントのキューを止める。
/// - [isRetryable]: ネットワーク断・429・5xx。時間をおけば直る見込みがある。
abstract interface class SendFailure implements Exception {
  /// HTTP の status。ネットワーク断（応答なし）は null。
  int? get statusCode;

  /// Misskey のエラーコード（`CONTENT_TOO_LONG` など）。あれば。
  String? get code;

  String get message;

  bool get isAuth;

  bool get isRetryable;
}

/// `notes/create` が失敗したときの型。
class NoteCreateException implements SendFailure {
  const NoteCreateException({
    this.statusCode,
    this.code,
    required this.message,
    this.retryable,
  });

  @override
  final int? statusCode;

  @override
  final String? code;

  @override
  final String message;

  /// 状態から決まらないときに、明示して上書きする。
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
      // 接続できなかった。Dio のタイムアウト・DNS 失敗・接続拒否。
      return true;
    }
    return status == 429 || status >= 500;
  }

  @override
  String toString() => 'NoteCreateException($statusCode $code): $message';
}

/// 下書き 1 件を投稿する口。
///
/// `misskey_dart` の `notes.create` は `createdNote` を捨てるので使わない
/// （design §11.1）。テストではフェイクに差し替える。
abstract class NoteCreateApi {
  /// 成功したら作成されたノートの ID を返す。
  ///
  /// [fileIds] は先に `drive/files/create` で得た ID（design §3.4）。
  /// 失敗は [NoteCreateException] で返す。
  Future<String> createNote({
    required Uri base,
    required String token,
    required String text,
    String? cw,
    required String visibility,
    required bool localOnly,
    String? replyId,
    String? renoteId,
    List<String> fileIds = const <String>[],
  });
}

/// 自前の Dio ラッパー。`LogInterceptor` は付けない（トークンと本文を出すため）。
class MisskeyNoteApi implements NoteCreateApi {
  MisskeyNoteApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  @override
  Future<String> createNote({
    required Uri base,
    required String token,
    required String text,
    String? cw,
    required String visibility,
    required bool localOnly,
    String? replyId,
    String? renoteId,
    List<String> fileIds = const <String>[],
  }) async {
    final Response<dynamic> response;
    try {
      response = await _dio.postUri<dynamic>(
        apiUri(base, ['api', 'notes', 'create']),
        data: <String, dynamic>{
          'i': token,
          'text': text,
          if (cw != null && cw.isNotEmpty) 'cw': cw,
          'visibility': visibility,
          'localOnly': localOnly,
          'replyId': ?replyId,
          'renoteId': ?renoteId,
          if (fileIds.isNotEmpty) 'fileIds': fileIds,
        },
        options: Options(
          // 4xx/5xx も本文を読みたいので、例外にせず自分で分類する。
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw NoteCreateException(message: describeDioError(e));
    }

    final error = ApiErrorBody.fromResponse(response, label: 'notes/create');
    if (!error.isSuccess) {
      throw NoteCreateException(
        statusCode: error.statusCode,
        code: error.code,
        message: error.message,
      );
    }

    final data = response.data;
    final note = data is Map ? data['createdNote'] : null;
    final id = note is Map ? note['id'] : null;
    if (id is! String || id.isEmpty) {
      // 200 なのにノートが読めない。ここで再送すると重複投稿になりうるので、
      // 再試行せず failed にする（design §3.5 の at-least-once の帰結）。
      throw const NoteCreateException(
        message: 'notes/create の応答に createdNote.id がありません',
        retryable: false,
      );
    }
    return id;
  }
}
