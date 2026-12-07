import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/theme.dart';
import 'package:stowstacksend/presentation/widgets/account_avatar.dart';

class ComposeScreen extends StatefulWidget {
  const ComposeScreen({super.key, required this.controller, this.draft});

  final HomeController controller;
  final DraftRow? draft;

  @override
  State<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends State<ComposeScreen> {
  late final TextEditingController _text;
  late final TextEditingController _cw;
  late DraftVisibility _visibility;
  late bool _localOnly;
  bool _cwEnabled = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    _text = TextEditingController(text: draft?.body ?? '');
    _cw = TextEditingController(text: draft?.cw ?? '');
    _cwEnabled = (draft?.cw ?? '').isNotEmpty;
    _visibility = draft == null
        ? widget.controller.defaultVisibility
        : DraftVisibility.fromWire(draft.visibility);
    _localOnly = draft?.localOnly ?? widget.controller.defaultLocalOnly;
    _text.addListener(_onTextChanged);
    _cw.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _text.dispose();
    _cw.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  bool get _canSave =>
      _text.text.trim().isNotEmpty ||
      (_cwEnabled && _cw.text.trim().isNotEmpty);

  Future<void> _save() async {
    if (!_canSave || _saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.controller.saveDraft(
        id: widget.draft?.id,
        text: _text.text,
        cw: _cwEnabled ? _cw.text : null,
        visibility: _visibility,
        localOnly: _localOnly,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.draft == null ? '書く' : '下書き'),
        actions: [
          TextButton(
            onPressed: _canSave && !_saving ? _save : null,
            child: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.controller.current case final account?) ...[
            Row(
              children: [
                AccountAvatar(account: account, radius: 14),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Text(
                    '@${account.username}@${account.host}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s4),
          ],
          TextField(
            controller: _text,
            autofocus: widget.draft == null,
            maxLines: null,
            minLines: 10,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              hintText: '本文',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('公開範囲'),
              const Spacer(),
              DropdownButton<DraftVisibility>(
                value: _visibility,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _visibility = value);
                  }
                },
                items: [
                  for (final v in DraftVisibility.values)
                    DropdownMenuItem(value: v, child: Text(v.label)),
                ],
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('ローカル限定'),
            value: _localOnly,
            onChanged: (value) => setState(() => _localOnly = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('CW'),
            value: _cwEnabled,
            onChanged: (value) => setState(() => _cwEnabled = value),
          ),
          if (_cwEnabled) ...[
            TextField(
              controller: _cw,
              maxLines: 2,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: 'CW',
                hintText: '内容の警告',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpace.s2),
          ],
          const SizedBox(height: AppSpace.s4),
          // design §3.5: notes/create に冪等キーがないので at-least-once。
          Text(
            'Wi-Fi 接続時に送信。応答が途切れると、ごく稀に重複投稿になります。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
