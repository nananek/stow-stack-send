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

/// 画像を大きく出す。`Esc` / 戻る / × / 背景タップのどれでも閉じる。
Future<void> showMediaPreview(
  BuildContext context, {
  required String path,
  String? alt,
}) {
  return showDialog<void>(
    context: context,
    // 背景タップでも閉じる。
    barrierDismissible: true,
    barrierColor: Colors.black87,
    useSafeArea: true,
    builder: (context) => _MediaPreviewDialog(path: path, alt: alt),
  );
}

class _MediaPreviewDialog extends StatelessWidget {
  const _MediaPreviewDialog({required this.path, this.alt});

  final String path;
  final String? alt;

  @override
  Widget build(BuildContext context) {
    final label = alt;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpace.s2),
      child: Stack(
        children: [
          // 画像は画面に収まる大きさで、全体を出す。
          InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Image.file(
              File(path),
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Padding(
                padding: EdgeInsets.all(AppSpace.s6),
                child: Text('画像を開けません', style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              key: const Key('media-preview-close'),
              tooltip: '閉じる',
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          if (label != null && label.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.all(AppSpace.s3),
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
  }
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

/// ネットワーク上の画像を大きく出す。× / 背景タップ / 戻るで閉じる。
Future<void> showNetworkMediaPreview(
  BuildContext context, {
  required String url,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black87,
    useSafeArea: true,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpace.s2),
      child: Stack(
        children: [
          InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Image.network(
              url,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
              errorBuilder: (_, _, _) => const Padding(
                padding: EdgeInsets.all(AppSpace.s6),
                child: Text('画像を開けません', style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              key: const Key('media-preview-close'),
              tooltip: '閉じる',
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    ),
  );
}
