import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

/// 圧縮そのものができない。送り直しても直らないので再試行しない。
class MediaCompressionException implements Exception {
  const MediaCompressionException(this.message);

  final String message;

  @override
  String toString() => 'MediaCompressionException: $message';
}

/// 圧縮後の 1 枚。送信時はこのパスを Drive へ上げる。
class CompressedImage {
  const CompressedImage({required this.path, required this.mime});

  final String path;
  final String mime;
}

/// 送信前の圧縮（design §11.3）。既定は長辺 2048px・品質 85。
///
/// テストではフェイクに差し替える。実装はプラグインを呼ぶので、
/// 端末（エミュレータ含む）でしか動かない。
abstract class ImageCompressor {
  Future<CompressedImage> compress(
    String path, {
    int maxDimension = 2048,
    int quality = 85,
  });
}

/// 長辺が [maxDimension] に収まるように縮尺した寸法。
///
/// 小さい画像は拡大しない。片方だけ 0 以下なら壊れた入力として扱い、
/// [maxDimension] 四方を返す（呼び出し側で圧縮を諦める判断に使う）。
({int width, int height}) scaledImageSize(
  int width,
  int height, {
  int maxDimension = 2048,
}) {
  if (width <= 0 || height <= 0 || maxDimension <= 0) {
    return (width: maxDimension, height: maxDimension);
  }
  final longSide = math.max(width, height);
  if (longSide <= maxDimension) {
    return (width: width, height: height);
  }
  final scale = maxDimension / longSide;
  final targetWidth = math.max(1, (width * scale).round());
  final targetHeight = math.max(1, (height * scale).round());
  return (width: targetWidth, height: targetHeight);
}

class FlutterImageCompressor implements ImageCompressor {
  const FlutterImageCompressor();

  @override
  Future<CompressedImage> compress(
    String path, {
    int maxDimension = 2048,
    int quality = 85,
  }) async {
    final source = File(path);
    if (!await source.exists()) {
      throw const MediaCompressionException('画像が見つかりません');
    }

    final int width;
    final int height;
    try {
      final size = await _dimensions(source);
      width = size.width;
      height = size.height;
    } on Object {
      throw const MediaCompressionException('画像の大きさを読めません');
    }

    final target = scaledImageSize(
      width,
      height,
      maxDimension: maxDimension,
    );
    final dir = Directory('${(await getTemporaryDirectory()).path}/stow_send');
    await dir.create(recursive: true);
    final dest = '${dir.path}/${DateTime.now().microsecondsSinceEpoch}.jpg';

    try {
      final result = await FlutterImageCompress.compressAndGetFile(
        source.path,
        dest,
        minWidth: target.width,
        minHeight: target.height,
        quality: quality,
        format: CompressFormat.jpeg,
        // EXIF は落とす。向きはプラグインが画素に反映する。
        keepExif: false,
      );
      if (result == null) {
        throw const MediaCompressionException('圧縮に失敗しました');
      }
      return CompressedImage(path: result.path, mime: 'image/jpeg');
    } on MediaCompressionException {
      rethrow;
    } on Object {
      throw const MediaCompressionException('画像を変換できません');
    }
  }

  /// 画素を展開せずに寸法だけ読む。
  Future<({int width, int height})> _dimensions(File file) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await file.readAsBytes(),
    );
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        return (width: descriptor.width, height: descriptor.height);
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }
}
