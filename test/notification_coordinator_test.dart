import 'dart:convert';

import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/note_probe.dart';
import 'package:stowstacksend/application/notification_coordinator.dart';
import 'package:stowstacksend/application/notification_presenter.dart';
import 'package:stowstacksend/application/notification_service.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

import 'support/fakes.dart';

const int _nowMs = 1700000000000;
const int _minute = 60000;

/// 取得のフェイク。呼ばれるたびに返信を 1 件保存する。
class FakeNotificationFetcher implements NotificationFetcher {
  FakeNotificationFetcher(this.db);

  final AppDatabase db;
  int calls = 0;

  @override
  Future<NotificationSyncSummary> fetch(AccountRow account) async {
    calls++;
    final at = _nowMs - 20 * _minute;
    await db
        .into(db.notifications)
        .insert(
          NotificationsCompanion.insert(
            id: 'a1:reply-1',
            accountId: account.id,
            notificationId: 'reply-1',
            type: 'reply',
            userId: const Value('u2'),
            noteId: const Value('child-1'),
            myNoteId: const Value('note-1'),
            payloadJson: jsonEncode(
              notificationJson(
                id: 'reply-1',
                type: 'reply',
                userId: 'u2',
                username: 'bob',
                host: 'example.com',
                noteId: 'child-1',
                replyId: 'note-1',
                text: '返信の本文',
                createdAt: at,
              ),
            ),
            createdAt: at,
            fetchedAt: _nowMs,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return const NotificationSyncSummary(sinceDate: 0, untilDate: _nowMs);
  }
}

/// プローブのフェイク。何回・どのアカウントで呼ばれたかだけ覚える。
class FakeProber implements NoteProber {
  int calls = 0;
  final List<String> accountIds = [];

  /// セットすると毎回これを投げる（提示が止まらないことの確認用）。
  Object? failWith;

  @override
  Future<void> run(AccountRow account) async {
    calls++;
    accountIds.add(account.id);
    final error = failWith;
    if (error != null) {
      throw error;
    }
  }
}

void main() {
  test('Wi-Fi があるときだけ取得し、取れた通知を提示する', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final tokens = MemoryTokenStore();
    await seedAccount(
      db,
      id: 'a1',
      tokenRef: 'ref-a1',
      tokens: tokens,
      lastNotificationFetchedAt: 0,
    );

    final notifier = RecordingNotifier();
    final fetcher = FakeNotificationFetcher(db);
    final relations = RelationCache(
      db: db,
      tokens: tokens,
      api: FakeRelationApi(),
      now: () => DateTime.fromMillisecondsSinceEpoch(_nowMs),
    );
    final presenter = NotificationPresenter(
      db: db,
      settings: SettingsService(db),
      relations: relations,
      notifier: notifier,
      now: () => DateTime.fromMillisecondsSinceEpoch(_nowMs),
    );
    final wifi = ValueNotifier<bool>(false);
    final prober = FakeProber();
    final coordinator = NotificationCoordinator(
      db: db,
      notifications: fetcher,
      presenter: presenter,
      probe: prober,
      sync: wifi,
      wifiAvailable: () => wifi.value,
    );
    addTearDown(coordinator.dispose);

    // オフラインでは取得しない（提示だけ）。
    await coordinator.runOnce();
    expect(fetcher.calls, 0);
    expect(prober.calls, 0);
    expect(notifier.shown, isEmpty);

    wifi.value = true;
    await coordinator.runOnce();
    expect(fetcher.calls, 1);
    // 取得の後、提示の前にプローブを 1 回。
    expect(prober.calls, 1);
    expect(prober.accountIds, ['a1']);
    expect(notifier.shown, hasLength(1));
    expect(notifier.shown.single.body, contains('返信の本文'));

    // 2 巡目は同じ行を取っても増えない。
    await coordinator.runOnce();
    expect(fetcher.calls, 2);
    expect(prober.calls, 2);
    expect(notifier.shown, hasLength(1));
  });

  test('プローブが失敗しても提示は続ける', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final tokens = MemoryTokenStore();
    await seedAccount(
      db,
      id: 'a1',
      tokenRef: 'ref-a1',
      tokens: tokens,
      lastNotificationFetchedAt: 0,
    );
    final notifier = RecordingNotifier();
    final fetcher = FakeNotificationFetcher(db);
    final relations = RelationCache(
      db: db,
      tokens: tokens,
      api: FakeRelationApi(),
      now: () => DateTime.fromMillisecondsSinceEpoch(_nowMs),
    );
    final presenter = NotificationPresenter(
      db: db,
      settings: SettingsService(db),
      relations: relations,
      notifier: notifier,
      now: () => DateTime.fromMillisecondsSinceEpoch(_nowMs),
    );
    final prober = FakeProber()..failWith = StateError('boom');
    final coordinator = NotificationCoordinator(
      db: db,
      notifications: fetcher,
      presenter: presenter,
      probe: prober,
      wifiAvailable: () => true,
    );
    addTearDown(coordinator.dispose);

    await coordinator.runOnce();

    expect(prober.calls, 1);
    expect(notifier.shown, hasLength(1));
  });
}
