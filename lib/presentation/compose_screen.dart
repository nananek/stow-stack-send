import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/media/photo_picker.dart';
import 'package:stowstacksend/presentation/theme.dart';
import 'package:stowstacksend/presentation/widgets/account_avatar.dart';

class ComposeScreen extends StatefulWidget {
  const ComposeScreen({
    super.key,
    required this.controller,
    this.draft,
    this.photoPicker,
    this.onSwitchAccount,
  });

  final HomeController controller;
  final DraftRow? draft;

  /// アカウント切り替え。新しい下書きのときだけ使える（下書きはアカウントに属する）。
  final Future<void> Function()? onSwitchAccount;

  /// テスト用の差し替え口。省略すると端末の Photo Picker を開く。
  final PhotoPicker? photoPicker;

  @override
  State<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends State<ComposeScreen> {
  late final TextEditingController _text;
  late final TextEditingController _cw;
  late final PhotoPicker _photoPicker;
  late DraftVisibility _visibility;
  late bool _localOnly;
  late List<DraftMedia> _media;
  bool _cwEnabled = false;
  bool _saving = false;
  bool _picking = false;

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
    _media = DraftMedia.decodeList(draft?.mediaJson);
    _photoPicker = widget.photoPicker ?? ImagePickerPhotoPicker();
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
      (_cwEnabled && _cw.text.trim().isNotEmpty) ||
      _media.isNotEmpty;

  bool get _canAddPhoto =>
      !_picking && _media.length < DraftMedia.maxCount;

  Future<void> _addPhotos() async {
    final remaining = DraftMedia.remainingSlots(_media.length);
    if (remaining <= 0 || _picking) {
      return;
    }
    setState(() => _picking = true);
    try {
      final picked = await _photoPicker.pick(limit: remaining);
      if (!mounted || picked.isEmpty) {
        return;
      }
      setState(() {
        _media = DraftMedia.appendWithinLimit(
          _media,
          picked.map(
            (photo) => DraftMedia(
              localPath: photo.path,
              mime: photo.mime,
            ),
          ),
        );
      });
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('写真を追加できませんでした')));
      }
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  void _updateAlt(int index, String value) {
    final media = _media[index];
    final trimmed = value.trim();
    _media[index] = DraftMedia(
      localPath: media.localPath,
      mime: media.mime,
      driveFileId: media.driveFileId,
      isSensitive: media.isSensitive,
      alt: trimmed.isEmpty ? null : value,
    );
  }

  void _setSensitive(int index, bool value) {
    final media = _media[index];
    setState(() {
      _media[index] = DraftMedia(
        localPath: media.localPath,
        mime: media.mime,
        driveFileId: media.driveFileId,
        isSensitive: value,
        alt: media.alt,
      );
    });
  }

  void _removePhoto(int index) {
    setState(() {
      _media = <DraftMedia>[..._media]..removeAt(index);
    });
  }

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
        media: _media,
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
          // 新規の下書きは、ここでアカウントを切り替えられる。
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final account = widget.controller.current;
              if (account == null) {
                return const SizedBox.shrink();
              }
              final canSwitch =
                  widget.draft == null &&
                  widget.onSwitchAccount != null &&
                  widget.controller.accounts.length > 1;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s4),
                child: InkWell(
                  onTap: canSwitch ? widget.onSwitchAccount : null,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s2,
                      vertical: AppSpace.s1,
                    ),
                    child: Row(
                      children: [
                        AccountAvatar(account: account, radius: 14),
                        const SizedBox(width: AppSpace.s2),
                        Flexible(
                          child: Text(
                            '@${account.username}@${account.host}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ),
                        if (canSwitch) ...[
                          const SizedBox(width: AppSpace.s1),
                          const Icon(
                            Icons.arrow_drop_down,
                            size: 18,
                            color: AppColors.muted,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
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
          const SizedBox(height: AppSpace.s4),
          _buildMediaSection(context),
          const SizedBox(height: AppSpace.s4),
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
          if (_media.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s1),
            Text(
              '写真は保存しただけではアップロードされません。送信したときにまとめて送ります。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMediaSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '写真 ${_media.length}/${DraftMedia.maxCount}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _canAddPhoto ? _addPhotos : null,
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
              label: Text(_media.isEmpty ? '写真を追加' : '追加'),
            ),
          ],
        ),
        for (var i = 0; i < _media.length; i++)
          _PhotoTile(
            key: ValueKey<String>(_media[i].localPath),
            media: _media[i],
            onAltChanged: (value) => _updateAlt(i, value),
            onSensitiveChanged: (value) => _setSensitive(i, value),
            onRemove: () => _removePhoto(i),
          ),
      ],
    );
  }
}

/// 1 枚ぶんの行。サムネイル・alt・センシティブ・削除。
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.media,
    required this.onAltChanged,
    required this.onSensitiveChanged,
    required this.onRemove,
  });

  final DraftMedia media;
  final ValueChanged<String> onAltChanged;
  final ValueChanged<bool> onSensitiveChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.s2),
      padding: const EdgeInsets.all(AppSpace.s2),
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Image.file(
                File(media.localPath),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.surfaceWarm,
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: media.alt ?? '',
                  maxLines: 2,
                  minLines: 1,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'alt（画像の説明）',
                    isDense: true,
                  ),
                  onChanged: onAltChanged,
                ),
                Row(
                  children: [
                    Checkbox(
                      value: media.isSensitive,
                      onChanged: (value) =>
                          onSensitiveChanged(value ?? false),
                    ),
                    const Text('センシティブ'),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: '写真を外す',
            icon: const Icon(Icons.close),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
