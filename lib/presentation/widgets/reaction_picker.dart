import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/presentation/theme.dart';
import 'package:stowstacksend/presentation/widgets/reaction_emoji.dart';

/// ピッカーに並べる標準の絵文字。Misskey は Unicode のリアクションを受け付ける。
const List<String> standardReactions = <String>[
  '👍',
  '🎉',
  '❤️',
  '😆',
  '😮',
  '😢',
  '😍',
  '🙏',
  '🔥',
  '👀',
  '💯',
  '🤔',
];

/// リアクションを選ぶシート（design §8.2）。
///
/// 標準の絵文字と、インスタンスのカスタム絵文字（`:name:`）をグリッドで出す。
/// カスタム絵文字は名前で絞り込める。選んだ値は [showModalBottomSheet] の
/// 結果として返す（取り消しなら null）。
class ReactionPicker extends StatefulWidget {
  const ReactionPicker({
    super.key,
    this.emojiUrls = const <String, String>{},
    this.selected,
  });

  /// カスタム絵文字の `name → url`。
  final Map<String, String> emojiUrls;

  /// いま付いている（積んでいる）リアクション。あれば印を付ける。
  final String? selected;

  /// シートを開き、選ばれた値を返す。
  static Future<String?> show(
    BuildContext context, {
    Map<String, String> emojiUrls = const <String, String>{},
    String? selected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReactionPicker(emojiUrls: emojiUrls, selected: selected),
    );
  }

  @override
  State<ReactionPicker> createState() => _ReactionPickerState();
}

class _ReactionPickerState extends State<ReactionPicker> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<MapEntry<String, String>> get _customEmojis {
    final entries = widget.emojiUrls.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return entries;
    }
    return [
      for (final entry in entries)
        if (entry.key.toLowerCase().contains(query)) entry,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final custom = _customEmojis;
    final showStandard = _query.trim().isEmpty;
    final options = <Widget>[
      if (showStandard)
        for (final reaction in standardReactions)
          _EmojiOption(
            key: ValueKey<String>('reaction-option-$reaction'),
            selected: widget.selected == reaction,
            onTap: () => Navigator.of(context).pop(reaction),
            child: Text(reaction, style: const TextStyle(fontSize: 24)),
          ),
      for (final entry in custom)
        _EmojiOption(
          key: ValueKey<String>('reaction-option-:${entry.key}:'),
          selected: widget.selected == ':${entry.key}:',
          onTap: () => Navigator.of(context).pop(':${entry.key}:'),
          child: ReactionEmoji(
            reaction: ':${entry.key}:',
            urls: widget.emojiUrls,
            size: 32,
          ),
        ),
    ];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: FractionallySizedBox(
        heightFactor: 0.6,
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s4,
                  AppSpace.s4,
                  AppSpace.s4,
                  AppSpace.s2,
                ),
                child: Text('リアクション', style: theme.textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: TextField(
                  controller: _search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: '絵文字の名前で絞る',
                    isDense: true,
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.s2),
              Expanded(
                child: options.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpace.s4),
                        child: Text(
                          '該当する絵文字がありません',
                          style: theme.textTheme.bodySmall,
                        ),
                      )
                    : GridView.count(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.s4,
                          vertical: AppSpace.s2,
                        ),
                        crossAxisCount: 6,
                        mainAxisSpacing: AppSpace.s1,
                        crossAxisSpacing: AppSpace.s1,
                        children: options,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// グリッドの 1 マス。選択中はアクセントの罫線で囲む。
class _EmojiOption extends StatelessWidget {
  const _EmojiOption({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.line,
          ),
          color: selected ? AppColors.surfaceWarm : AppColors.paper,
        ),
        child: child,
      ),
    );
  }
}
