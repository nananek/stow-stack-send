import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/note_api.dart';
import 'package:stowstacksend/infrastructure/notify/local_notifier.dart';

import 'support/fakes.dart';

/// テスト 1 本ぶんの世界。時刻と sleep を握って、待たずに進める。
class World {
  World({
    required this.db,
    required this.drafts,
    required this.accounts,
    required this.gate,
    required this.api,
    required this.fileApi,
    required this.compressor,
    required this.tokens,
    required this.notifier,
    required this.settings,
  });

  final AppDatabase db;
  final DraftService drafts;
  final AccountService accounts;
  final FakeNetworkGate gate;
  final FakeNoteApi api;
  final FakeDriveFileApi fileApi;
  final FakeImageCompressor compressor;
  final MemoryTokenStore tokens;
  final RecordingNotifier notifier;
  final SettingsService settings;

  late final SyncOrchestrator sync;
  final List<Duration> sleeps = [];
  DateTime clock = DateTime(2026, 1, 1, 12);
}

Future<World> makeWorld({required bool wifi}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final tokens = MemoryTokenStore();
  final accounts = AccountService(db: db, tokens: tokens);
  final drafts = DraftService(db: db);
  final gate = FakeNetworkGate(wifi: wifi);
  final api = FakeNoteApi();
  final fileApi = FakeDriveFileApi();
  final compressor = FakeImageCompressor();
  final notifier = RecordingNotifier();
  final settings = SettingsService(db);
  await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);

  final world = World(
    db: db,
    drafts: drafts,
    accounts: accounts,
    gate: gate,
    api: api,
    fileApi: fileApi,
    compressor: compressor,
    tokens: tokens,
    notifier: notifier,
    settings: settings,
  );
  world.sync = SyncOrchestrator(
    drafts: drafts,
    accounts: accounts,
    gate: gate,
    tokens: tokens,
    api: api,
    fileApi: fileApi,
    compressor: compressor,
    notifier: notifier,
    settings: settings,
    sleep: (d) async => world.sleeps.add(d),
    now: () => world.clock,
    random: Random(7),
  );
  return world;
}

void main() {
  test('Wi-Fi が無ければ送らずに queued のまま', () async {
    final w = await makeWorld(wifi: false);
    final draft = await w.drafts.create(accountId: 'a1', text: 'Wi-Fi 待ち');

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    expect(w.api.calls, isEmpty);
    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.queued.wire);
    expect(row.attemptCount, 0);
    expect(row.nextAttemptAt, isNull);
    await w.db.close();
  });

  test('Wi-Fi があれば送って sent になり sentNoteId が入る', () async {
    final w = await makeWorld(wifi: true);
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '送る本文',
      cw: 'ネタバレ',
      visibility: DraftVisibility.home,
      localOnly: true,
    );

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.sent.wire);
    expect(row.sentNoteId, 'note-1');
    expect(row.sentAt, isNotNull);
    expect(row.nextAttemptAt, isNull);

    final call = w.api.calls.single;
    expect(call['base'], 'https://misskey.example');
    expect(call['token'], 'token');
    expect(call['text'], '送る本文');
    expect(call['cw'], 'ネタバレ');
    expect(call['visibility'], 'home');
    expect(call['localOnly'], true);
    await w.db.close();
  });

  test('5xx は queued に戻してバックオフし、時刻が来たら再送する', () async {
    final w = await makeWorld(wifi: true);
    w.api.failures.add(
      const NoteCreateException(statusCode: 503, message: 'サーバーが混んでいます'),
    );
    final draft = await w.drafts.create(accountId: 'a1', text: '再送する');

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    var row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.queued.wire);
    expect(row.attemptCount, 1);
    expect(row.lastErrorCode, '503');
    expect(row.lastErrorMessage, 'サーバーが混んでいます');
    // 5 秒 ±20%。
    final wait = row.nextAttemptAt! - w.clock.millisecondsSinceEpoch;
    expect(wait, inInclusiveRange(4000, 6000));

    w.clock = w.clock.add(const Duration(seconds: 7));
    await w.sync.drain();

    row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.sent.wire);
    expect(row.sentNoteId, 'note-1');
    expect(w.api.calls, hasLength(2));
    await w.db.close();
  });

  test('5 回失敗したら failed にして諦める', () async {
    final w = await makeWorld(wifi: true);
    for (var i = 0; i < 5; i++) {
      w.api.failures.add(
        const NoteCreateException(statusCode: 500, message: 'たいちょうふりょう'),
      );
    }
    final draft = await w.drafts.create(accountId: 'a1', text: '何度も落ちる');

    await w.sync.enqueue(draft.id);
    await w.sync.drain();
    for (var i = 0; i < 4; i++) {
      w.clock = w.clock.add(const Duration(minutes: 20));
      await w.sync.drain();
    }

    final row = (await w.drafts.find(draft.id))!;
    expect(w.api.calls, hasLength(5));
    expect(row.state, DraftState.failed.wire);
    expect(row.attemptCount, 5);
    expect(row.nextAttemptAt, isNull);
    expect(row.sentNoteId, isNull);
    await w.db.close();
  });

  test('入力エラー（400）は再試行せず failed', () async {
    final w = await makeWorld(wifi: true);
    w.api.failures.add(
      const NoteCreateException(
        statusCode: 400,
        code: 'CONTENT_TOO_LONG',
        message: '本文が長すぎます',
      ),
    );
    final draft = await w.drafts.create(accountId: 'a1', text: '長すぎる本文');

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.failed.wire);
    expect(row.attemptCount, 1);
    expect(row.lastErrorCode, 'CONTENT_TOO_LONG');
    expect(w.api.calls, hasLength(1));
    expect(w.sleeps, isEmpty);
    await w.db.close();
  });

  test('401 は blocked にし、そのアカウントのキューを止める', () async {
    final w = await makeWorld(wifi: true);
    w.api.failures.add(
      const NoteCreateException(statusCode: 401, message: '認証が切れています'),
    );
    final first = await w.drafts.create(accountId: 'a1', text: 'ひとつめ');
    final second = await w.drafts.create(accountId: 'a1', text: 'ふたつめ');

    await w.sync.enqueue(first.id);
    await w.sync.drain();
    expect((await w.drafts.find(first.id))!.state, DraftState.blocked.wire);

    await w.sync.enqueue(second.id);
    await w.sync.drain();

    // 同じアカウントなので、2 件目は手を出さない。
    expect(w.api.calls, hasLength(1));
    expect((await w.drafts.find(second.id))!.state, DraftState.queued.wire);

    // 再認証できたとして、手動の再試行からは流れる。
    w.api.failures.clear();
    await w.sync.enqueue(first.id);
    await w.sync.drain();

    expect((await w.drafts.find(first.id))!.state, DraftState.sent.wire);
    expect((await w.drafts.find(second.id))!.state, DraftState.sent.wire);
    expect(w.api.calls, hasLength(3));
    await w.db.close();
  });

  test('起動時に sending のまま残った行を queued に戻す', () async {
    final w = await makeWorld(wifi: false);
    final draft = await w.drafts.create(accountId: 'a1', text: '落ちた行');
    await (w.db.update(w.db.drafts)..where((t) => t.id.equals(draft.id))).write(
      const DraftsCompanion(
        state: Value('sending'),
        sendingStartedAt: Value(1),
      ),
    );

    await w.sync.start();

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.queued.wire);
    expect(row.sendingStartedAt, isNull);
    expect(w.gate.startCount, 1);
    expect(w.api.calls, isEmpty);
    await w.db.close();
  });

  test('古い順に 1 件ずつ、前の送信から 1 秒あける', () async {
    final w = await makeWorld(wifi: false);
    final third = await w.drafts.create(accountId: 'a1', text: '3 番目');
    final first = await w.drafts.create(accountId: 'a1', text: '1 番目');
    final second = await w.drafts.create(accountId: 'a1', text: '2 番目');
    await _setUpdatedAt(w.db, third.id, 300);
    await _setUpdatedAt(w.db, first.id, 100);
    await _setUpdatedAt(w.db, second.id, 200);

    for (final draft in [third, first, second]) {
      await w.sync.enqueue(draft.id);
    }
    expect(w.api.calls, isEmpty);

    w.gate.set(true);
    await w.sync.drain();

    expect(
      w.api.calls.map((c) => c['text']),
      ['1 番目', '2 番目', '3 番目'],
    );
    expect(
      w.sleeps.where((d) => d == const Duration(seconds: 1)),
      hasLength(2),
    );
    await w.db.close();
  });

  test('送信中に次の送信指示が入っても取りこぼさない', () async {
    final w = await makeWorld(wifi: true);
    final hold = Completer<void>();
    w.api.hold = hold;
    final first = await w.drafts.create(accountId: 'a1', text: '1 件目');
    final second = await w.drafts.create(accountId: 'a1', text: '2 件目');

    await w.sync.enqueue(first.id); // 送信を始めて hold で止まる
    await w.sync.enqueue(second.id); // 走っている束に合図を足す
    w.api.hold = null;
    hold.complete();
    await w.sync.drain();
    await Future<void>.delayed(Duration.zero);

    expect(w.api.calls.map((c) => c['text']), ['1 件目', '2 件目']);
    expect((await w.drafts.find(first.id))!.state, DraftState.sent.wire);
    expect((await w.drafts.find(second.id))!.state, DraftState.sent.wire);
    await w.db.close();
  });

  test('送信済み・送信中の下書きは送信指示を受け付けない', () async {
    final w = await makeWorld(wifi: false);
    final draft = await w.drafts.create(accountId: 'a1', text: 'もう送った');
    await (w.db.update(w.db.drafts)..where((t) => t.id.equals(draft.id))).write(
      const DraftsCompanion(state: Value('sent'), sentNoteId: Value('note-9')),
    );

    await w.sync.enqueue(draft.id);
    w.gate.set(true);
    await w.sync.drain();

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.sent.wire);
    expect(row.sentNoteId, 'note-9');
    expect(w.api.calls, isEmpty);
    await w.db.close();
  });

  test('送信できたら lastPostedAt が入る（クールタイムの起点）', () async {
    final w = await makeWorld(wifi: true);
    final draft = await w.drafts.create(accountId: 'a1', text: '投稿');
    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    final account = (await w.accounts.find('a1'))!;
    expect(account.lastPostedAt, w.clock.millisecondsSinceEpoch);
    await w.db.close();
  });

  test('返信の下書きは replyId を送り、成功で lastPostedAt が進む', () async {
    final w = await makeWorld(wifi: true);
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '返信です',
      replyId: 'note-parent',
    );
    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.sent.wire);
    expect(w.api.calls.single['replyId'], 'note-parent');
    // 返信も notes/create。クールタイムの起点を進める（design §8.3）。
    final account = (await w.accounts.find('a1'))!;
    expect(account.lastPostedAt, w.clock.millisecondsSinceEpoch);
    await w.db.close();
  });

  test('5 回失敗で「送信できませんでした」を 1 通出す', () async {
    final w = await makeWorld(wifi: true);
    for (var i = 0; i < 5; i++) {
      w.api.failures.add(
        const NoteCreateException(statusCode: 500, message: 'たいちょうふりょう'),
      );
    }
    final draft = await w.drafts.create(accountId: 'a1', text: '長い本文の下書き');
    await w.sync.enqueue(draft.id);
    await w.sync.drain();
    for (var i = 0; i < 4; i++) {
      w.clock = w.clock.add(const Duration(minutes: 20));
      await w.sync.drain();
    }

    expect((await w.drafts.find(draft.id))!.state, DraftState.failed.wire);
    final shown = w.notifier.shown.where(
      (n) => n.id == NotificationIds.syncFailure,
    );
    expect(shown, hasLength(1));
    expect(shown.single.channel, LocalNotificationChannel.stow);
    expect(shown.single.title, '送信できませんでした');
    await w.db.close();
  });

  test('Wi-Fi 復帰で下書きの件数を出し、0 件なら取り下げる', () async {
    final w = await makeWorld(wifi: false);
    await w.drafts.create(accountId: 'a1', text: '1');
    await w.drafts.create(accountId: 'a1', text: '2');

    await w.sync.start();
    w.gate.set(true);
    await pumpEventQueue();

    final shown = w.notifier.shown.where(
      (n) => n.id == NotificationIds.draftStack,
    );
    expect(shown, isNotEmpty);
    final last = shown.last;
    expect(last.title, '下書き 2 件（送信待ち 0）');
    expect(last.lines, hasLength(1));
    expect(last.lines.single, contains('2 件'));
    await w.db.close();
  });

  test('送信済みが 30 日を過ぎたら消し、新しいものは残す', () async {
    final w = await makeWorld(wifi: false);
    final old = await w.drafts.create(accountId: 'a1', text: '古い送信済み');
    final fresh = await w.drafts.create(accountId: 'a1', text: '新しい送信済み');
    final local = await w.drafts.create(accountId: 'a1', text: '未送信');

    final oldAt = w.clock.subtract(const Duration(days: 31)).millisecondsSinceEpoch;
    final newAt = w.clock.subtract(const Duration(days: 3)).millisecondsSinceEpoch;
    for (final (id, at) in [(old.id, oldAt), (fresh.id, newAt)]) {
      await (w.db.update(w.db.drafts)..where((t) => t.id.equals(id))).write(
        DraftsCompanion(
          state: const Value('sent'),
          sentAt: Value(at),
        ),
      );
    }

    final removed = await w.drafts.deleteSentBefore(
      w.clock.subtract(const Duration(days: 30)).millisecondsSinceEpoch,
    );

    expect(removed, 1);
    expect(await w.drafts.find(old.id), isNull);
    expect(await w.drafts.find(fresh.id), isNotNull);
    expect(await w.drafts.find(local.id), isNotNull);
    await w.db.close();
  });

  test('全部送ったら下書きの通知を取り下げる', () async {
    final w = await makeWorld(wifi: false);
    final draft = await w.drafts.create(accountId: 'a1', text: '1 件だけ');

    await w.sync.start();
    w.gate.set(true);
    await pumpEventQueue();
    expect(
      w.notifier.shown.where((n) => n.id == NotificationIds.draftStack),
      isNotEmpty,
    );

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    expect((await w.drafts.find(draft.id))!.state, DraftState.sent.wire);
    expect(w.notifier.cancelled, contains(NotificationIds.draftStack));
    await w.db.close();
  });
}

Future<void> _setUpdatedAt(AppDatabase db, String id, int value) =>
    (db.update(db.drafts)..where((t) => t.id.equals(id))).write(
      DraftsCompanion(updatedAt: Value(value)),
    );
