import 'package:dio/dio.dart';

/// Misskey のエラー応答から、状態遷移に要る材料だけを取り出す。
class ApiErrorBody {
  const ApiErrorBody({
    required this.statusCode,
    required this.message,
    this.code,
  });

  /// [label] は既定メッセージに使うエンドポイント名（`notes/create` など）。
  factory ApiErrorBody.fromResponse(
    Response<dynamic> response, {
    required String label,
  }) {
    final status = response.statusCode ?? 0;
    final data = response.data;
    final error = data is Map ? data['error'] : null;
    final code =
        error is Map && error['code'] is String ? error['code'] as String : null;
    final message = error is Map && error['message'] is String
        ? error['message'] as String
        : '$label が $status を返しました';
    return ApiErrorBody(statusCode: status, code: code, message: message);
  }

  final int statusCode;
  final String? code;
  final String message;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// Dio の失敗を、トークンや本文を含まない日本語 1 行にする。
String describeDioError(DioException e) {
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
