import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/presentation/theme.dart';

/// 設定。項目は縦に並べ、増えてもスクロールで足せる形にする。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final HomeController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _pickDefaultVisibility() async {
    final current = widget.controller.defaultVisibility;
    final picked = await showDialog<DraftVisibility>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('標準の公開範囲'),
        children: [
          for (final v in DraftVisibility.values)
            ListTile(
              title: Text(v.label),
              trailing: v == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(context).pop(v),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      await widget.controller.setDefaultVisibility(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => ListView(
          children: [
            const _SectionHeader('投稿'),
            ListTile(
              title: const Text('標準の公開範囲'),
              subtitle: Text(widget.controller.defaultVisibility.label),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDefaultVisibility,
            ),
            SwitchListTile(
              title: const Text('標準でローカル限定'),
              subtitle: const Text('新しい下書きで最初からオンにします'),
              value: widget.controller.defaultLocalOnly,
              onChanged: (value) =>
                  widget.controller.setDefaultLocalOnly(value: value),
            ),
            const Divider(height: 1),
            const _SectionHeader('このアプリについて'),
            const ListTile(
              title: Text('Stow Stack Send'),
              subtitle: Text('Wi-Fi が戻るまで下書きを溜める Misskey クライアント'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s4,
        AppSpace.s6,
        AppSpace.s4,
        AppSpace.s2,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.muted,
        ),
      ),
    );
  }
}
