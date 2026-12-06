import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// `notes/create` が失敗したときの型。
///
/// 呼び出し側（[SyncOrchestrator]）はこの 2 つの判定だけで状態を決める。
/// - [isAuth]: 401/403。アカウントのキューを止める。
/// - [isRetryable]: ネットワーク断・429・5xx。時間をおけば直る見込みがある。
class NoteCreateException implements Exception {
  const NoteCreateException({
    this.statusCode,
    this.code,
    required this.message,
    this.retryable,
  });

  /// HTTP の status。ネットワーク断（応答なし）は null。
  final int? statusCode;

  /// Misskey のエラーコード（`CONTENT_TOO_LONG` など）。あれば。
  final String? code;

  final String message;

  /// 状態から決まらないときに、明示して上書きする。
  final bool? retryable;

  bool get isAuth => statusCode == 401 || statusCode == 403;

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
        },
        options: Options(
          // 4xx/5xx も本文を読みたいので、例外にせず自分で分類する。
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw NoteCreateException(message: _describeDio(e));
    }

    final status = response.statusCode ?? 0;
    final data = response.data;
    if (status < 200 || status >= 300) {
      final error = data is Map ? data['error'] : null;
      final code = error is Map && error['code'] is String
          ? error['code'] as String
          : null;
      final message = error is Map && error['message'] is String
          ? error['message'] as String
          : 'notes/create が $status を返しました';
      throw NoteCreateException(
        statusCode: status,
        code: code,
        message: message,
      );
    }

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

  String _describeDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '接続がタイムアウトしました';
      case DioExceptionType.connectionError:
        return 'インスタンスに接続できません';
      case DioExceptionType.badCertificate:
        return '証明書を検証できません';
      case DioExceptionType.cancel:
        return '送信を取り消しました';
      case DioExceptionType.badResponse:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return e.message ?? '送信に失敗しました';
    }
  }
}
