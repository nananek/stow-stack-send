import 'dart:convert';

/// 下書きに添える写真 1 枚（design §9.2 / §11.3）。
///
/// [driveFileId] は送信確定時に `drive/files/create` が返した ID。まだ
/// アップロードしていなければ null。書きかけではアップロードしないので、
/// 下書きを保存した時点では常に null から始まる。
class DraftMedia {
  const DraftMedia({
    required this.localPath,
    required this.mime,
    this.driveFileId,
    this.isSensitive = false,
    this.alt,
  });

  /// 1 件の下書きに添えられる上限（design §11.3）。
  static const int maxCount = 16;

  final String localPath;
  final String mime;
  final String? driveFileId;
  final bool isSensitive;
  final String? alt;

  bool get isUploaded => driveFileId != null && driveFileId!.isNotEmpty;

  DraftMedia copyWith({
    String? localPath,
    String? mime,
    String? driveFileId,
    bool? isSensitive,
    String? alt,
  }) {
    return DraftMedia(
      localPath: localPath ?? this.localPath,
      mime: mime ?? this.mime,
      driveFileId: driveFileId ?? this.driveFileId,
      isSensitive: isSensitive ?? this.isSensitive,
      alt: alt ?? this.alt,
    );
  }

  Map<String, Object?> toJson() {
    final trimmedAlt = alt?.trim();
    return <String, Object?>{
      'localPath': localPath,
      'mime': mime,
      if (isUploaded) 'driveFileId': driveFileId,
      if (isSensitive) 'isSensitive': true,
      if (trimmedAlt != null && trimmedAlt.isNotEmpty) 'alt': trimmedAlt,
    };
  }

  /// 1 件ぶんの JSON。形が壊れている行は null（下書きごと捨てない）。
  static DraftMedia? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    final localPath = value['localPath'];
    final mime = value['mime'];
    if (localPath is! String || localPath.isEmpty) {
      return null;
    }
    if (mime is! String || mime.isEmpty) {
      return null;
    }
    final driveFileId = value['driveFileId'];
    final alt = value['alt'];
    return DraftMedia(
      localPath: localPath,
      mime: mime,
      driveFileId:
          driveFileId is String && driveFileId.isNotEmpty ? driveFileId : null,
      isSensitive: value['isSensitive'] == true,
      alt: alt is String && alt.trim().isNotEmpty ? alt : null,
    );
  }

  /// `mediaJson` 列を読む。壊れていても空リストにする。
  static List<DraftMedia> decodeList(String? json) {
    if (json == null || json.isEmpty) {
      return const <DraftMedia>[];
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      return const <DraftMedia>[];
    }
    if (decoded is! List) {
      return const <DraftMedia>[];
    }
    final media = <DraftMedia>[];
    for (final item in decoded) {
      final parsed = fromJson(item);
      if (parsed != null) {
        media.add(parsed);
      }
      if (media.length == maxCount) {
        break;
      }
    }
    return media;
  }

  /// `mediaJson` 列に書く。上限を超えた分は捨てる。
  static String encodeList(Iterable<DraftMedia> media) {
    return jsonEncode(
      media.take(maxCount).map((m) => m.toJson()).toList(growable: false),
    );
  }

  /// 既存に足して上限まで。入りきらない分は捨てる。
  static List<DraftMedia> appendWithinLimit(
    List<DraftMedia> current,
    Iterable<DraftMedia> incoming,
  ) {
    return <DraftMedia>[
      ...current,
      ...incoming,
    ].take(maxCount).toList(growable: false);
  }

  /// あと何枚足せるか。0 なら写真は追加できない。
  static int remainingSlots(int currentCount) {
    final remaining = maxCount - currentCount;
    return remaining < 0 ? 0 : remaining;
  }
}

/// 拡張子から MIME を推測する。`XFile.mimeType` が null のときの保険。
String mediaMimeForPath(String path) {
  final dot = path.lastIndexOf('.');
  final ext = dot >= 0 ? path.substring(dot + 1).toLowerCase() : '';
  switch (ext) {
    case 'png':
      return 'image/png';
    case 'gif':
      return 'image/gif';
    case 'webp':
      return 'image/webp';
    case 'heic':
    case 'heif':
      return 'image/heic';
    default:
      return 'image/jpeg';
  }
}
