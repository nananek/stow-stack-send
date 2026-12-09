import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/emoji_cache.dart';
import 'package:stowstacksend/application/timeline_controller.dart';
import 'package:stowstacksend/application/notification_inbox.dart';
import 'package:stowstacksend/infrastructure/misskey/timeline_api.dart';
import 'package:stowstacksend/presentation/theme.dart';
import 'package:stowstacksend/presentation/widgets/media_thumb.dart';
import 'package:stowstacksend/presentation/widgets/mfm_text.dart';

/// 自分のノートを読むページ。
///
/// 送ったものを端末に残さない代わりに、ここでサーバー上の自分のノートを見る。
///
/// 画像の有無で絞らない（`withFiles` は付けない）。
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({
    super.key,
    required this.controller,
    this.emojis,
  });

  final TimelineController controller;

  /// カスタム絵文字の解決。無ければ `:name:` のまま出す。
  final EmojiCache? emojis;

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final _scroll = ScrollController();
  Map<String, String> _emojiUrls = const {};
  bool _loadingEmojis = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _scroll.addListener(_onScroll);
    widget.controller.load();
    _loadEmojis();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _scroll.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onScroll() {
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      widget.controller.loadMore();
    }
  }

  Future<void> _loadEmojis() async {
    final cache = widget.emojis;
    if (cache == null || _loadingEmojis) {
      return;
    }
    _loadingEmojis = true;
    final urls = await cache.resolveForReactions(widget.controller.account.host, [
      for (final note in widget.controller.notes) ...note.emojis.keys,
    ]);
    if (mounted) {
      setState(() => _emojiUrls = urls);
    }
    _loadingEmojis = false;
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('タイムライン'),
        actions: [
          IconButton(
            key: const Key('timeline-refresh'),
            onPressed: controller.refresh,
            tooltip: '更新',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: _buildBody(controller, now),
      ),
    );
  }

  Widget _buildBody(TimelineController controller, DateTime now) {
    if (controller.notes.isEmpty && controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.notes.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: AppSpace.s6),
          Center(
            child: Text(
              controller.error ?? 'まだノートがありません',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      itemCount: controller.notes.length + 1,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == controller.notes.length) {
          return Padding(
            padding: const EdgeInsets.all(AppSpace.s4),
            child: Center(
              child: controller.loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      controller.hasMore ? '' : 'ここまで',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
            ),
          );
        }
        final note = controller.notes[index];
        return _NoteTile(
          note: note,
          now: now,
          emojiUrls: {..._emojiUrls, ...note.emojis},
        );
      },
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.note,
    required this.now,
    required this.emojiUrls,
  });

  final TimelineNote note;
  final DateTime now;
  final Map<String, String> emojiUrls;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cw = note.contentWarning;
    final text = note.text;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s4,
        vertical: AppSpace.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatRelativeTime(note.createdAt, now: now),
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
          if (cw != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s1),
              child: Text(
                'CW: $cw',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ),
          if (text != null && text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s1),
              child: MfmText(
                text: text,
                emojiUrls: emojiUrls,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          if (note.mediaUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s2),
              child: Wrap(
                spacing: AppSpace.s2,
                runSpacing: AppSpace.s2,
                children: [
                  for (final url in note.mediaUrls)
                    NetworkMediaThumb(url: url, size: 96),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
