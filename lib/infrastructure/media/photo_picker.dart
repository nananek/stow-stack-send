import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stowstacksend/domain/draft_media.dart';

/// 選んだ 1 枚。写真はアプリ専用の場所へ写してあるので、下書きが残る限り読める。
class PickedPhoto {
  const PickedPhoto({required this.path, required this.mime});

  final String path;
  final String mime;
}

/// 端末の写真を選ぶ口。
///
/// Android 13 以降は OS の Photo Picker が開く（image_picker が選ぶ）。
/// 選ぶだけでアップロードはしない。送信確定まで端末に置く（design §11.3）。
abstract class PhotoPicker {
  /// 最大 [limit] 枚。0 以下なら何もせず空を返す。
  Future<List<PickedPhoto>> pick({required int limit});
}

class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<List<PickedPhoto>> pick({required int limit}) async {
    if (limit <= 0) {
      return const <PickedPhoto>[];
    }
    final files = await _picker.pickMultiImage(
      limit: limit,
      // 位置情報などの EXIF は要らない。写真への広い権限も要求しない。
      requestFullMetadata: false,
    );
    if (files.isEmpty) {
      return const <PickedPhoto>[];
    }

    // ピッカーが返すのはキャッシュ上の一時ファイル。OS が消すことがあるので、
    // 下書き用の場所へ写す。ここではまだアップロードしない。
    final dir = Directory(
      '${(await getApplicationSupportDirectory()).path}/draft_media',
    );
    await dir.create(recursive: true);
    final picked = <PickedPhoto>[];
    for (final file in files.take(limit)) {
      final mime = _normalizeMime(file.mimeType) ?? mediaMimeForPath(file.path);
      final dest = File('${dir.path}/${_uniqueName(mime, picked.length)}');
      await File(file.path).copy(dest.path);
      picked.add(PickedPhoto(path: dest.path, mime: mime));
    }
    return picked;
  }

  String? _normalizeMime(String? mime) {
    if (mime == null || !mime.startsWith('image/')) {
      return null;
    }
    return mime;
  }

  String _uniqueName(String mime, int index) {
    final ext = switch (mime) {
      'image/png' => 'png',
      'image/gif' => 'gif',
      'image/webp' => 'webp',
      'image/heic' || 'image/heif' => 'heic',
      _ => 'jpg',
    };
    return '${DateTime.now().microsecondsSinceEpoch}_$index.$ext';
  }
}
