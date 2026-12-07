import 'package:dio/dio.dart';
import 'package:stowstacksend/domain/relation.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// `users/relation` が失敗したときの型。
///
/// 呼び出し側（[RelationCache]）はこれを含む失敗では通信前のキャッシュを使う。
class RelationFetchException implements Exception {
  const RelationFetchException({this.statusCode, required this.message});

  final int? statusCode;
  final String message;

  bool get isAuth => statusCode == 401 || statusCode == 403;

  @override
  String toString() => 'RelationFetchException($statusCode): $message';
}

/// フォロー関係を引く口（design §6.4）。テストではフェイクに差し替える。
///
/// 単数版と配列版を分けて持つ。1 人だけのときに配列版を叩くと、サーバー側で
/// 自分のフォロー全件とフォロワー全件を引くため重い。
abstract class RelationApi {
  /// `userId` を 1 つだけ渡す単数版。見つからなければ null。
  Future<RelationSnapshot?> one({
    required Uri base,
    required String token,
    required String userId,
  });

  /// `userId` を配列で渡す版。[userIds] は 50 件まで。
  Future<List<RelationSnapshot>> many({
    required Uri base,
    required String token,
    required List<String> userIds,
  });
}

/// 自前の Dio ラッパー。`LogInterceptor` は付けない（トークンを出すため）。
class MisskeyRelationApi implements RelationApi {
  MisskeyRelationApi({Dio? dio}) : _dio = dio ?? defaultDio();

  /// 配列版に一度で渡せる上限。design §6.4 のとおり 50 件ずつ。
  static const int maxBatchSize = 50;

  final Dio _dio;

  @override
  Future<RelationSnapshot?> one({
    required Uri base,
    required String token,
    required String userId,
  }) async {
    final rows = await _post(base, token, userId);
    return rows.isEmpty ? null : rows.first;
  }

  @override
  Future<List<RelationSnapshot>> many({
    required Uri base,
    required String token,
    required List<String> userIds,
  }) async {
    if (userIds.isEmpty) {
      return const <RelationSnapshot>[];
    }
    if (userIds.length == 1) {
      final row = await one(base: base, token: token, userId: userIds.single);
      return row == null ? const <RelationSnapshot>[] : [row];
    }
    return _post(base, token, userIds);
  }

  /// `userId` には文字列（単数版）か配列（配列版）が入る。応答はどちらも配列。
  Future<List<RelationSnapshot>> _post(
    Uri base,
    String token,
    Object userId,
  ) async {
    final Response<dynamic> response;
    try {
      response = await _dio.postUri<dynamic>(
        apiUri(base, ['api', 'users', 'relation']),
        data: <String, dynamic>{'i': token, 'userId': userId},
        options: Options(
          // 4xx/5xx も本文を読みたいので、例外にせず自分で分類する。
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw RelationFetchException(message: _describeDio(e));
    }

    final status = response.statusCode ?? 0;
    final data = response.data;
    if (status < 200 || status >= 300) {
      final error = data is Map ? data['error'] : null;
      final message = error is Map && error['message'] is String
          ? error['message'] as String
          : 'users/relation が $status を返しました';
      throw RelationFetchException(statusCode: status, message: message);
    }

    // 仕様では常に配列。単数のオブジェクトを返す実装にも耐える。
    final rows = data is List
        ? data
        : (data is Map ? <Object?>[data] : const <Object?>[]);
    return [
      for (final row in rows)
        if (row is Map) ?_tryParse(row),
    ];
  }

  RelationSnapshot? _tryParse(Map<dynamic, dynamic> row) {
    try {
      return RelationSnapshot.fromJson(Map<String, dynamic>.from(row));
    } on FormatException {
      // id が無い行は使えない。1 行のせいでバッチ全体を捨てない。
      return null;
    }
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
        return '取得を取り消しました';
      case DioExceptionType.badResponse:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return e.message ?? 'フォロー関係の取得に失敗しました';
    }
  }
}
