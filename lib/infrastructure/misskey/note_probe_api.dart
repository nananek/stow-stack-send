import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_error.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// 後追いプローブの通信失敗（design §7.1 / §7.3 / §7.4）。
///
/// [isRetryable] が true のときは `probedAt` を立てず、次の Wi-Fi で
/// 同じノートをもう一度探す。ネットワーク断・429・5xx がこれにあたる。
class NoteProbeException implements Exception {
  const NoteProbeException({
    this.statusCode,
    this.code,
    required this.message,
    this.retryable,
  });

  /// HTTP の status。ネットワーク断（応答なし）は null。
  final int? statusCode;

  /// Misskey のエラーコード。あれば。
  final String? code;

  final String message;

  /// 状態から決まらないときに明示して上書きする。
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
  String toString() => 'NoteProbeException($statusCode $code): $message';
}

/// プローブが読むノート 1 件（design §7.3 / §7.4 / §7.5）。
///
/// `notes/children` と `users/notes` の応答を、スコアとフィルタに要る分だけ
/// 抜き出したもの。`payloadJson` は持たない（通知本文に出すのは本文だけ）。
class ProbeNote {
  const ProbeNote({
    required this.id,
    required this.userId,
    required this.createdAt,
    this.text,
    this.contentWarning,
    this.replyId,
    this.renoteId,
    this.threadId,
    this.mentions = const <String>[],
  });

  factory ProbeNote.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('note without id');
    }
    final userId =
        _string(json['userId']) ?? _string(_map(json['user'])?['id']);
    if (userId == null) {
      throw const FormatException('note without userId');
    }
    final createdAt = _timestamp(json['createdAt']);
    if (createdAt == null) {
      throw const FormatException('note without createdAt');
    }
    final mentions = json['mentions'];
    return ProbeNote(
      id: id,
      userId: userId,
      createdAt: createdAt,
      text: _string(json['text']),
      contentWarning: _string(json['cw']),
      replyId: _string(json['replyId']),
      renoteId: _string(json['renoteId']),
      threadId: _string(json['threadId']),
      mentions: [
        if (mentions is List)
          for (final mention in mentions)
            if (_string(mention) != null) _string(mention)!,
      ],
    );
  }

  final String id;

  /// 著者のユーザー ID。
  final String userId;

  /// ノートの時刻（ms）。
  final int createdAt;

  final String? text;
  final String? contentWarning;

  /// 返信先。
  final String? replyId;

  /// 引用元・Renote 元。
  final String? renoteId;

  /// スレッドの起点。
  final String? threadId;

  /// メンションされたユーザー ID の配列。
  final List<String> mentions;

  /// 本文の無い Renote。通知には載せない（design §7.5）。
  bool get isPureRenote =>
      renoteId != null && (text == null || text!.trim().isEmpty);

  static Map<String, dynamic>? _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  static String? _string(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static int? _timestamp(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value)?.millisecondsSinceEpoch;
    }
    return null;
  }
}

/// プローブ B / A の口。テストではフェイクに差し替える。
///
/// どちらも `read:account` を要求しない（design §2）。窓は必ず両側を閉じる。
abstract class NoteProbeApi {
  /// `notes/children`（design §7.3）。返信と本文付きの引用Renote を返す。
  Future<List<ProbeNote>> children({
    required Uri base,
    required String token,
    required String noteId,
    required int sinceDate,
    required int untilDate,
    int limit = 10,
  });

  /// `users/notes`（design §7.4）。窓の中の相手のノートを新しい順に返す。
  Future<List<ProbeNote>> userNotes({
    required Uri base,
    required String token,
    required String userId,
    required int sinceDate,
    required int untilDate,
    int limit = 3,
  });
}

/// 自前の Dio ラッパー。`LogInterceptor` は付けない（トークンを出すため）。
class MisskeyNoteProbeApi implements NoteProbeApi {
  MisskeyNoteProbeApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  @override
  Future<List<ProbeNote>> children({
    required Uri base,
    required String token,
    required String noteId,
    required int sinceDate,
    required int untilDate,
    int limit = 10,
  }) => _post(
    base,
    <String>['notes', 'children'],
    label: 'notes/children',
    body: <String, dynamic>{
      'i': token,
      'noteId': noteId,
      'sinceDate': sinceDate,
      'untilDate': untilDate,
      'limit': limit,
    },
  );

  @override
  Future<List<ProbeNote>> userNotes({
    required Uri base,
    required String token,
    required String userId,
    required int sinceDate,
    required int untilDate,
    int limit = 3,
  }) => _post(
    base,
    <String>['users', 'notes'],
    label: 'users/notes',
    body: <String, dynamic>{
      'i': token,
      'userId': userId,
      'sinceDate': sinceDate,
      'untilDate': untilDate,
      // 純粋Renote はクライアント側で落とすので、取得自体は含める。
      'withRenotes': true,
      // `withReplies` と `withFiles` は同時指定できない（design §7.4）。
      'withReplies': false,
      'withChannelNotes': false,
      'allowPartial': true,
      'limit': limit,
    },
  );

  Future<List<ProbeNote>> _post(
    Uri base,
    List<String> segments, {
    required String label,
    required Map<String, dynamic> body,
  }) async {
    final Response<dynamic> response;
    try {
      response = await _dio.postUri<dynamic>(
        apiUri(base, ['api', ...segments]),
        data: body,
        options: Options(
          // 4xx/5xx も本文を読みたいので、例外にせず自分で分類する。
          validateStatus: (_) => true,
        ),
      );
    } on DioException catch (e) {
      throw NoteProbeException(message: describeDioError(e));
    }

    final error = ApiErrorBody.fromResponse(response, label: label);
    if (!error.isSuccess) {
      throw NoteProbeException(
        statusCode: error.statusCode,
        code: error.code,
        message: error.message,
      );
    }

    final data = response.data;
    if (data is! List) {
      throw NoteProbeException(
        message: '$label の応答が配列ではありません',
        retryable: false,
      );
    }
    return [
      for (final row in data)
        if (row is Map) ProbeNote.fromJson(Map<String, dynamic>.from(row)),
    ];
  }
}
