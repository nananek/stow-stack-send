import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/presentation/theme.dart';

/// 添えた画像のサムネイル。**全体**を出す（切り抜かない）。
///
/// タップで拡大表示。拡大は閉じる手段を必ず 3 つ用意する:
/// 右上の ×、背景のタップ、端末の戻る（`Navigator.pop`）。
class MediaThumb extends StatelessWidget {
  const MediaThumb({
    super.key,
    required this.path,
    this.size = 72,
    this.alt,
    this.radius = 6,
  });

  final String path;

  /// 正方形の一辺。
  final double size;
  final String? alt;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showMediaPreview(context, path: path, alt: alt),
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.file(
          File(path),
          // 切り抜かずに全体を見せる。
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image_outlined,
            color: AppColors.muted,
          ),
        ),
      ),
    );
  }
}

/// 画像を大きく出す（黒地に全体、縁取りなし）。
///
/// 閉じる: 右上の × / 背景のタップ / 端末の戻る。
Future<void> showMediaPreview(
  BuildContext context, {
  required String path,
  String? alt,
}) {
  return _showPreview(
    context,
    image: Image.file(
      File(path),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Text(
        '画像を開けません',
        style: TextStyle(color: Colors.white),
      ),
    ),
    caption: alt,
  );
}

/// ネットワーク上の画像のサムネイル。タップで拡大（全体を出す）。
class NetworkMediaThumb extends StatelessWidget {
  const NetworkMediaThumb({
    super.key,
    required this.url,
    this.size = 96,
    this.radius = 6,
  });

  final String url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showNetworkMediaPreview(context, url: url),
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image_outlined,
            color: AppColors.muted,
          ),
        ),
      ),
    );
  }
}

/// ネットワーク上の画像を大きく出す。
Future<void> showNetworkMediaPreview(
  BuildContext context, {
  required String url,
}) {
  return _showPreview(
    context,
    image: Image.network(
      url,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const CircularProgressIndicator(strokeWidth: 2),
      errorBuilder: (_, _, _) => const Text(
        '画像を開けません',
        style: TextStyle(color: Colors.white),
      ),
    ),
  );
}

/// 画面いっぱいの黒地に画像を 1 枚。× は画面の右上（セーフエリア内）に固定する。
///
/// 画像に枠は付けない。`Dialog` を使わないのは、端末の幅いっぱいに出すため
/// （`insetPadding` の分だけ縮むのを避ける）。
Future<void> _showPreview(
  BuildContext context, {
  required Widget image,
  String? caption,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black,
    useSafeArea: false,
    builder: (context) {
      final label = caption;
      return Stack(
        fit: StackFit.expand,
        children: [
          // 背景のタップでも閉じる。
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const ColoredBox(color: Colors.black),
          ),
          // 画像は切り抜かず、画面に収まる大きさで中央に。
          // Center の外側（余白）は当たらないので、背景タップで閉じられる。
          Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: image,
            ),
          ),
          if (label != null && label.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s4),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          // × は画面の右上に固定。
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: IconButton(
                key: const Key('media-preview-close'),
                tooltip: '閉じる',
                iconSize: 28,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black45,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      );
    },
  );
}
