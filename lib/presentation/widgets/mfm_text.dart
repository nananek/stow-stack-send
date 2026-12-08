import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mfm/mfm.dart';

/// MFM を描く（本文・CW・返信・引用の表示用）。
///
/// `mfm_parser` / `mfm` は MIT（© 2023 sorairo、misskey_dart と同じ作者）。
/// `:name:` は [emojiUrls] にあれば画像で、無ければそのまま文字で出す。
class MfmText extends StatelessWidget {
  const MfmText({
    super.key,
    required this.text,
    this.emojiUrls = const <String, String>{},
    this.style,
    this.maxLines,
  });

  final String text;
  final Map<String, String> emojiUrls;
  final TextStyle? style;
  final int? maxLines;

  /// `name` か `name@host` のどちらでも引けるようにする。
  String? _urlFor(String name) =>
      emojiUrls[name] ?? emojiUrls[name.split('@').first];

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    return Mfm(
      mfmText: text,
      style: base,
      maxLines: maxLines,
      // 絵文字はアニメーションさせない（通知の一覧で落ち着かせる）。
      isUseAnimation: false,
      emojiBuilder: (context, name, emojiStyle) {
        final url = _urlFor(name);
        // 行の高さを超えない大きさにする。絵文字で行が伸びると読みにくい。
        final fontSize = emojiStyle?.fontSize ?? base.fontSize ?? 14;
        final lineHeight = fontSize * (base.height ?? 1.2);
        final size = math.min(fontSize * 1.3, lineHeight);
        final fallback = Text(':$name:', style: emojiStyle ?? base);
        if (url == null) {
          return fallback;
        }
        return Image.network(
          url,
          width: size,
          height: size,
          semanticLabel: name,
          errorBuilder: (_, _, _) => fallback,
        );
      },
    );
  }
}
