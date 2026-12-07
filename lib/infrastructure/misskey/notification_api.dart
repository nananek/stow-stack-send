import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// `i/notifications` が失敗したときの型。
///
/// [NotificationService] はこれを投げられたらカーソルを進めずに終わる
/// （design §2.1 の 6「途中で落ちても 60 秒の重なりと一意制約でリカバリできる」）。
class NotificationFetchException implements Exception {
  const NotificationFetchException({
    this.statusCode,
    required this.message,
    this.retryable,
  });

  /// HTTP の status。ネットワーク断（応答なし）は null。
  final int? statusCode;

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
      return true;
    }
    return status == 429 || status >= 500;
  }

  @override
  String toString() => 'NotificationFetchException($statusCode): $message';
}

/// `i/notifications` の 1 件のうち、このアプリが読む分（design §2.2）。
///
/// `raw` には応答の 1 件をそのまま持つ。返信・引用の本文や CW は
/// `payloadJson` として保存し、表示側で読む。
class MisskeyNotification {
  const MisskeyNotification({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.raw,
    this.userId,
    this.noteId,
    this.reaction,
    this.replyId,
    this.renoteId,
  });

  factory MisskeyNotification.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final type = json['type'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('i/notifications returned a row without id');
    }
    if (type is! String || type.isEmpty) {
      throw const FormatException(
        'i/notifications returned a row without type',
      );
    }
    final createdAt = _parseTimestamp(json['createdAt']);
    if (createdAt == null) {
      throw const FormatException(
        'i/notifications returned a row without createdAt',
      );
    }

    final user = json['user'];
    final note = json['note'];
    final reaction = json['reaction'];
    return MisskeyNotification(
      id: id,
      type: type,
      createdAt: createdAt,
      raw: json,
      userId: user is Map ? _stringOrNull(user['id']) : null,
      noteId: note is Map ? _stringOrNull(note['id']) : null,
      reaction: reaction is String ? reaction : null,
      replyId: note is Map ? _stringOrNull(note['replyId']) : null,
      renoteId: note is Map ? _stringOrNull(note['renoteId']) : null,
    );
  }

  /// Misskey の通知 ID。
  final String id;

  /// `reaction` / `reply` / `quote`。それ以外は取得しない。
  final String type;

  /// 通知の時刻（ms）。
  final int createdAt;

  /// 応答の 1 件をそのまま。
  final Map<String, dynamic> raw;

  /// リアクター・返信者・引用者。
  final String? userId;

  /// `note.id`。reaction ではリアクションされた自分のノート、
  /// reply / quote では子ノート（返信・引用そのもの）。
  final String? noteId;

  /// reaction の絵文字（`:name:` を含む生の値）。
  final String? reaction;

  /// `note.replyId`。reply のときの自分のノート。
  final String? replyId;

  /// `note.renoteId`。quote のときの自分のノート。
  final String? renoteId;

  /// 通知をまとめる単位になる自分のノート ID（design §2.2 / §6.1）。
  ///
  /// reaction はリアクションされたノートそのもの、reply は `replyId`、
  /// quote は `renoteId`。取れないものは対象外として捨てる。
  String? get myNoteId => switch (type) {
    'reaction' => noteId,
    'reply' => replyId,
    'quote' => renoteId,
    _ => null,
  };

  static String? _stringOrNull(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static int? _parseTimestamp(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value)?.millisecondsSinceEpoch;
    }
    return null;
  }
}

/// 通知を取る口。テストではフェイクに差し替える。
abstract class NotificationApi {
  /// [sinceDate] / [untilDate] は ms。[untilId] は「この ID より古いもの」。
  ///
  /// 新しい順に最大 [limit] 件を返す。`markAsRead` は常に false
  /// （他クライアントの未読を消さない。design §2.1）。
  Future<List<MisskeyNotification>> fetch({
    required Uri base,
    required String token,
    required List<String> includeTypes,
    required int limit,
    int? sinceDate,
    int? untilDate,
    String? untilId,
  });
}

/// `i/notifications` の POST 本文。`markAsRead` は常に false で固定
/// （他クライアントの未読を消さない。design §2.1）。
Map<String, dynamic> notificationRequestBody({
  required String token,
  required List<String> includeTypes,
  required int limit,
  int? sinceDate,
  int? untilDate,
  String? untilId,
}) => <String, dynamic>{
  'i': token,
  'includeTypes': includeTypes,
  'markAsRead': false,
  'limit': limit,
  'sinceDate': ?sinceDate,
  'untilDate': ?untilDate,
  'untilId': ?untilId,
};

/// 自前の Dio ラッパー。`LogInterceptor` は付けない（トークンを出すため）。
class MisskeyNotificationApi implements NotificationApi {
  MisskeyNotificationApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  @override
  Future<List<MisskeyNotification>> fetch({
    required Uri base,
    required String token,
    required List<String> includeTypes,
    required int limit,
    int? sinceDate,
    int? untilDate,
    String? untilId,
  }) async {
    final Response<dynamic> response;
    try {
      response = await _dio.postUri<dynamic>(
        apiUri(base, ['api', 'i', 'notifications']),
        data: notificationRequestBody(
          token: token,
          includeTypes: includeTypes,
          limit: limit,
          sinceDate: sinceDate,
          untilDate: untilDate,
          untilId: untilId,
        ),
        options: Options(
          // 4xx/5xx も本文を読みたいので、例外にせず自分で分類する。
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw NotificationFetchException(message: _describeDio(e));
    }

    final status = response.statusCode ?? 0;
    final data = response.data;
    if (status < 200 || status >= 300) {
      final error = data is Map ? data['error'] : null;
      final message = error is Map && error['message'] is String
          ? error['message'] as String
          : 'i/notifications が $status を返しました';
      throw NotificationFetchException(statusCode: status, message: message);
    }
    if (data is! List) {
      throw const NotificationFetchException(
        message: 'i/notifications の応答が配列ではありません',
        retryable: false,
      );
    }

    return [
      for (final row in data)
        if (row is Map<String, dynamic>)
          MisskeyNotification.fromJson(row)
        else if (row is Map)
          MisskeyNotification.fromJson(Map<String, dynamic>.from(row)),
    ];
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
        return e.message ?? '通知の取得に失敗しました';
    }
  }
}
