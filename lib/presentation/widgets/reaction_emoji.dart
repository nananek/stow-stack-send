import 'package:material_ui/material_ui.dart';

/// リアクションの表示。`:name:` は、URL が分かれば画像で、分からなければ
/// そのまま文字で出す（design の「リアクションは画像で」）。
class ReactionEmoji extends StatelessWidget {
  const ReactionEmoji({
    super.key,
    required this.reaction,
    this.urls = const <String, String>{},
    this.size = 16,
  });

  final String? reaction;
  final Map<String, String> urls;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = (reaction == null || reaction!.isEmpty) ? '♥' : reaction!;
    final name = value.startsWith(':') && value.endsWith(':')
        ? value.substring(1, value.length - 1)
        : null;
    final url = name == null ? null : urls[name];
    if (url == null) {
      // 解決できない `:name@host:` は長い。行を壊さないよう切る。
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: size * 5),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: size * 0.6),
        ),
      );
    }
    return Image.network(
      url,
      width: size,
      height: size,
      // 絵文字は装飾。読み上げでは名前を出す。
      semanticLabel: name,
      errorBuilder: (_, _, _) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: size * 5),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: size * 0.6),
        ),
      ),
    );
  }
}
