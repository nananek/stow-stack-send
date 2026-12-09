import 'package:dio/dio.dart';
import 'package:stowstacksend/infrastructure/misskey/api_uri.dart';

/// 自分のノート 1 件（タイムライン用の最小限）。
class TimelineNote {
  const TimelineNote({
    required this.id,
    this.text,
    this.contentWarning,
    required this.createdAt,
    this.mediaUrls = const <String>[],
    this.emojis = const <String, String>{},
  });

  final String id;
  final String? text;
  final String? contentWarning;

  /// サーバーの時刻（ms）。
  final int createdAt;

  /// 添付画像の URL（表示用。動画などは除く）。
  final List<String> mediaUrls;

  /// 本文・CW で使われている絵文字（`name` か `name@host` → URL）。
  final Map<String, String> emojis;

  /// `users/notes` の 1 件を読む。読めない項目は落とす。
  static TimelineNote? parse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final id = raw['id'];
    final createdAt = raw['createdAt'];
    if (id is! String || id.isEmpty || createdAt is! String) {
      return null;
    }
    final at = DateTime.tryParse(createdAt);
    if (at == null) {
      return null;
    }
    return TimelineNote(
      id: id,
      text: raw['text'] is String ? raw['text'] as String : null,
      contentWarning: raw['cw'] is String ? raw['cw'] as String : null,
      createdAt: at.millisecondsSinceEpoch,
      mediaUrls: [
        for (final file in (raw['files'] is List ? raw['files'] as List : []))
          if (file is Map)
            ?(file['thumbnailUrl'] is String
                ? file['thumbnailUrl'] as String
                : file['url'] is String
                ? file['url'] as String
                : null),
      ],
      emojis: {
        if (raw['emojis'] is Map)
          for (final entry in (raw['emojis'] as Map).entries)
            if (entry.key is String && entry.value is String)
              entry.key as String: entry.value as String,
      },
    );
  }
}

/// 自分のタイムライン（`users/notes`）を取る。
class TimelineApi {
  TimelineApi({Dio? dio}) : _dio = dio ?? defaultDio();

  final Dio _dio;

  Future<List<TimelineNote>> userNotes({
    required Uri base,
    required String token,
    required String userId,
    int limit = 20,
    String? untilId,
  }) async {
    final response = await _dio.postUri<dynamic>(
      apiUri(base, ['api', 'users', 'notes']),
      data: <String, dynamic>{
        'i': token,
        'userId': userId,
        'limit': limit,
        // `withFiles: true` は「ファイル付きだけ」に絞るフィルタ。付けない。
        ?untilId == null ? null : 'untilId': untilId,
      },
    );
    final data = response.data;
    if (data is! List) {
      return const [];
    }
    return [for (final item in data) ?TimelineNote.parse(item)];
  }
}
