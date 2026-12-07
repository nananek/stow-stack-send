import 'dart:async';

import 'package:drift/drift.dart' show OrderingMode, OrderingTerm;
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/emoji_cache.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/application/note_probe.dart';
import 'package:stowstacksend/application/notification_inbox.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/presentation/note_reactions_screen.dart';
import 'package:stowstacksend/presentation/theme.dart';

/// 通知の画面が必要とするもの。main で 1 つ作り、ホームから渡す。
///
/// [settings] / [relations] / [followUps] は無くても動く（その場合は既定の
/// `mutual` で、関係が分からないリアクションは非表示になる）。
class NotificationScreenDeps {
  const NotificationScreenDeps({
    required this.db,
    this.settings,
    this.relations,
    this.followUps,
    this.emojis,
    this.sync,
    this.home,
    this.now,
  });

  final AppDatabase db;
  final SettingsService? settings;
  final RelationCache? relations;
  final NoteFollowUpSource? followUps;
  final EmojiCache? emojis;

  /// リアクションを積む送信キュー（design §8.2）。無ければ DB に直接積む。
  final SyncOrchestrator? sync;

  /// 返信の下書きを作る元（design §8.1）。無ければ返信ボタンは押せない。
  final HomeController? home;

  final DateTime Function()? now;

  /// 画面ごとの依存を足す。ホームは手元のアカウントの送信キューを渡す。
  NotificationScreenDeps copyWith({
    SyncOrchestrator? sync,
    HomeController? home,
  }) {
    return NotificationScreenDeps(
      db: db,
      settings: settings,
      relations: relations,
      followUps: followUps,
      emojis: emojis,
      sync: sync ?? this.sync,
      home: home ?? this.home,
      now: now,
    );
  }
}

/// アプリ内の通知一覧（design §6.1）。自分のノート 1 つにつき 1 行。
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.deps});

  final NotificationScreenDeps deps;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationNoteGroup>? _groups;
  Map<String, AccountRow> _accounts = const {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final db = widget.deps.db;
      final rows = await (db.select(
        db.notifications,
      )..orderBy([(t) => OrderingTerm(expression: t.createdAt)])).get();
      final accounts = await db.select(db.accounts).get();
      if (!mounted) {
        return;
      }
      setState(() {
        _groups = groupNotifications(rows);
        _accounts = {for (final account in accounts) account.id: account};
        _error = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _error = e.toString());
    }
  }

  Future<void> _open(NotificationNoteGroup group) async {
    final account = _accounts[group.accountId];
    if (account == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteReactionsScreen(
          deps: widget.deps,
          account: account,
          myNoteId: group.myNoteId,
        ),
      ),
    );
    if (mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('通知')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s6),
          child: Text(error, textAlign: TextAlign.center),
        ),
      );
    }
    final groups = _groups;
    if (groups == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (groups.isEmpty) {
      return const Center(child: Text('通知はまだありません'));
    }
    final now = widget.deps.now?.call();
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final group = groups[index];
        return ListTile(
          title: Text(
            group.noteText ?? '(本文なし)',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${group.breakdown} ・ '
            '${formatRelativeTime(group.latestAt, now: now)}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(group),
        );
      },
    );
  }
}

/// OS 通知のタップから開く（design §6.5）。
///
/// payload は `myNoteId`。見つかればそのノートの詳細、無ければ一覧を開く。
/// アカウントはノートの行から決め、アカウント選択は挟まない。
///
/// 画面が閉じるまで待たない（呼び出し元は通知シェードなので待つ相手がない）。
Future<void> openNotificationFromPayload(
  NavigatorState navigator,
  NotificationScreenDeps deps,
  String? myNoteId,
) async {
  if (myNoteId != null && myNoteId.isNotEmpty) {
    final db = deps.db;
    final row =
        await (db.select(db.notifications)
              ..where((t) => t.myNoteId.equals(myNoteId))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (row != null) {
      final account = await (db.select(
        db.accounts,
      )..where((t) => t.id.equals(row.accountId))).getSingleOrNull();
      if (account != null) {
        unawaited(
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => NoteReactionsScreen(
                deps: deps,
                account: account,
                myNoteId: myNoteId,
              ),
            ),
          ),
        );
        return;
      }
    }
  }
  unawaited(
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => NotificationsScreen(deps: deps)),
    ),
  );
}
