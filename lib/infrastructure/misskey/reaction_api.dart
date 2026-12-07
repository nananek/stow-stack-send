import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_error.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';
import 'package:stowstacksend/infrastructure/misskey/note_api.dart'
    show SendFailure;

/// 応答をどう扱うか（design §8.2 のエラー表）。
///
/// [success] は「送り直す必要がない」。`ALREADY_REACTED` を成功に寄せるのは、
/// `sending` のまま落ちた行を起動時に `queued` へ戻して再送しても、
/// 二重にリアクションが付かないようにするため。
enum ReactionErrorKind {
  /// 成功、または既に目的の状態（`ALREADY_REACTED` / `NOT_REACTED`）。
  success,

  /// 401 / 403。アカウントのキューを止める。
  auth,

  /// 429・5xx・通信断。時間をおいて送り直す。
  retryable,

  /// 直しても通らない（`NO_SUCH_NOTE` など）。
  permanent,
}

/// `notes/reactions/*` が失敗したときの型。
class ReactionFailure implements SendFailure {
  const ReactionFailure({
    this.statusCode,
    this.code,
    required this.message,
    this.kind = ReactionErrorKind.retryable,
  });

  @override
  final int? statusCode;

  @override
  final String? code;

  @override
  final String message;

  final ReactionErrorKind kind;

  @override
  bool get isAuth => kind == ReactionErrorKind.auth;

  @override
  bool get isRetryable => kind == ReactionErrorKind.retryable;

  @override
  String toString() => 'ReactionFailure($statusCode $code): $message';
}

/// 永続的に失敗する Misskey のエラーコード。
const Set<String> permanentReactionErrorCodes = <String>{
  'NO_SUCH_NOTE',
  'CANNOT_REACT_TO_RENOTE',
  'YOU_HAVE_BEEN_BLOCKED',
};

/// 既に目的の状態になっている Misskey のエラーコード。
const Set<String> okReactionErrorCodes = <String>{
  'ALREADY_REACTED',
  'NOT_REACTED',
};

/// 応答から状態遷移を決める。通信断（status なし）は再試行。
ReactionErrorKind classifyReactionError({int? statusCode, String? code}) {
  // 400 でも「もう付いている／もう無い」は成功として扱う。
  if (code != null && okReactionErrorCodes.contains(code)) {
    return ReactionErrorKind.success;
  }
  if (statusCode == 401 || statusCode == 403) {
    return ReactionErrorKind.auth;
  }
  if (code != null && permanentReactionErrorCodes.contains(code)) {
    return ReactionErrorKind.permanent;
  }
  if (statusCode == null) {
    // 接続できなかった。Dio のタイムアウト・DNS 失敗・接続拒否。
    return ReactionErrorKind.retryable;
  }
  if (statusCode == 429 || statusCode >= 500) {
    return ReactionErrorKind.retryable;
  }
  // 入力エラーなど。送り直しても直らない。
  return ReactionErrorKind.permanent;
}

/// `notes/reactions/create` / `delete` の本文。
Map<String, dynamic> reactionRequestBody({
  required String token,
  required String noteId,
  String? reaction,
}) => <String, dynamic>{'i': token, 'noteId': noteId, 'reaction': ?reaction};

/// リアクションの送信口。
///
/// `ALREADY_REACTED` / `NOT_REACTED` は成功として返す（例外にしない）。
/// 失敗は [ReactionFailure] で返し、状態遷移は [ReactionFailure.isAuth] /
/// [ReactionFailure.isRetryable] だけで決める。
abstract class ReactionApi {
  Future<void> create({
    required Uri base,
    required String token,
    required String noteId,
    required String reaction,
  });

  Future<void> delete({
    required Uri base,
    required String token,
    required String noteId,
  });
}

/// 自前の Dio ラッパー。`LogInterceptor` は付けない（トークンを出すため）。
class MisskeyReactionApi implements ReactionApi {
  MisskeyReactionApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  @override
  Future<void> create({
    required Uri base,
    required String token,
    required String noteId,
    required String reaction,
  }) => _post(
    base: base,
    segments: const ['api', 'notes', 'reactions', 'create'],
    body: reactionRequestBody(token: token, noteId: noteId, reaction: reaction),
    label: 'notes/reactions/create',
  );

  @override
  Future<void> delete({
    required Uri base,
    required String token,
    required String noteId,
  }) => _post(
    base: base,
    segments: const ['api', 'notes', 'reactions', 'delete'],
    body: reactionRequestBody(token: token, noteId: noteId),
    label: 'notes/reactions/delete',
  );

  Future<void> _post({
    required Uri base,
    required List<String> segments,
    required Map<String, dynamic> body,
    required String label,
  }) async {
    final Response<dynamic> response;
    try {
      response = await _dio.postUri<dynamic>(
        apiUri(base, segments),
        data: body,
        options: Options(
          // 4xx/5xx も本文（エラーコード）を読みたいので、例外にしない。
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw ReactionFailure(message: describeDioError(e));
    }

    final error = ApiErrorBody.fromResponse(response, label: label);
    if (error.isSuccess) {
      return;
    }
    final kind = classifyReactionError(
      statusCode: error.statusCode,
      code: error.code,
    );
    if (kind == ReactionErrorKind.success) {
      return;
    }
    throw ReactionFailure(
      statusCode: error.statusCode,
      code: error.code,
      message: error.message,
      kind: kind,
    );
  }
}
