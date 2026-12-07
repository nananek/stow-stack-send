import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/reaction_service.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/pending_reaction.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/reaction_api.dart';
import 'package:stowstacksend/infrastructure/notify/local_notifier.dart';

import 'support/fakes.dart';

/// リアクションのキューのテスト 1 本ぶんの世界。時刻と sleep を握る。
class World {
  World({
    required this.db,
    required this.accounts,
    required this.drafts,
    required this.reactions,
    required this.gate,
    required this.notes,
    required this.reactionApi,
    required this.tokens,
    required this.notifier,
    required this.settings,
    required this.journal,
    required this.sleeps,
  });

  final AppDatabase db;
  final AccountService accounts;
  final DraftService drafts;
  final ReactionService reactions;
  final FakeNetworkGate gate;
  final FakeNoteApi notes;
  final FakeReactionApi reactionApi;
  final MemoryTokenStore tokens;
  final RecordingNotifier notifier;
  final SettingsService settings;
  final List<String> journal;
  final List<Duration> sleeps;

  late final SyncOrchestrator sync;
  DateTime clock = DateTime(2026, 1, 1, 12);
}

Future<World> makeWorld() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final tokens = MemoryTokenStore();
  final accounts = AccountService(db: db, tokens: tokens);
  final drafts = DraftService(db: db);
  final gate = FakeNetworkGate();
  final journal = <String>[];
  final notes = FakeNoteApi(onCreate: () => journal.add('note'));
  final reactionApi = FakeReactionApi(journal: journal);
  final notifier = RecordingNotifier();
  final settings = SettingsService(db);
  await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);

  // 時刻はテストが進める。DB の並び順も同じ時計で決める。
  late final World world;
  final reactions = ReactionService(db: db, now: () => world.clock);
  world = World(
    db: db,
    accounts: accounts,
    drafts: drafts,
    reactions: reactions,
    gate: gate,
    notes: notes,
    reactionApi: reactionApi,
    tokens: tokens,
    notifier: notifier,
    settings: settings,
    journal: journal,
    sleeps: <Duration>[],
  );
  world.sync = SyncOrchestrator(
    drafts: drafts,
    accounts: accounts,
    gate: gate,
    tokens: tokens,
    api: notes,
    reactions: world.reactions,
    reactionApi: reactionApi,
    notifier: notifier,
    settings: settings,
    sleep: (d) async => world.sleeps.add(d),
    now: () => world.clock,
    random: Random(7),
  );
  return world;
}

void main() {
  group('エラー分類', () {
    test('ALREADY_REACTED と NOT_REACTED は成功', () {
      expect(
        classifyReactionError(statusCode: 400, code: 'ALREADY_REACTED'),
        ReactionErrorKind.success,
      );
      expect(
        classifyReactionError(statusCode: 400, code: 'NOT_REACTED'),
        ReactionErrorKind.success,
      );
    });

    test(
      'NO_SUCH_NOTE / CANNOT_REACT_TO_RENOTE / YOU_HAVE_BEEN_BLOCKED は恒久失敗',
      () {
        for (final code in [
          'NO_SUCH_NOTE',
          'CANNOT_REACT_TO_RENOTE',
          'YOU_HAVE_BEEN_BLOCKED',
        ]) {
          expect(
            classifyReactionError(statusCode: 400, code: code),
            ReactionErrorKind.permanent,
            reason: code,
          );
        }
      },
    );

    test('401 / 403 は認証切れ、429・5xx・通信断は再試行', () {
      expect(classifyReactionError(statusCode: 401), ReactionErrorKind.auth);
      expect(classifyReactionError(statusCode: 403), ReactionErrorKind.auth);
      expect(
        classifyReactionError(statusCode: 429),
        ReactionErrorKind.retryable,
      );
      expect(
        classifyReactionError(statusCode: 503),
        ReactionErrorKind.retryable,
      );
      expect(classifyReactionError(), ReactionErrorKind.retryable);
    });

    test('その他の 4xx は送り直さない', () {
      expect(
        classifyReactionError(statusCode: 400, code: 'SOMETHING'),
        ReactionErrorKind.permanent,
      );
    });
  });

  test('add は create を呼び sent になる。lastPostedAt は進めない', () async {
    final w = await makeWorld();
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );

    w.gate.set(true);
    await w.sync.drain();

    final after = (await w.reactions.find(row.id))!;
    expect(after.state, PendingReactionState.sent.wire);
    expect(after.sentAt, w.clock.millisecondsSinceEpoch);
    expect(after.lastErrorCode, isNull);
    expect(w.reactionApi.calls.single['op'], 'create');
    expect(w.reactionApi.calls.single['noteId'], 'n1');
    expect(w.reactionApi.calls.single['reaction'], '👍');
    expect(w.notes.calls, isEmpty);

    final account = (await w.accounts.find('a1'))!;
    expect(account.lastPostedAt, isNull);
    expect(account.lastNotificationFetchedAt, isNull);
    await w.db.close();
  });

  test('ALREADY_REACTED は成功として sent にする', () async {
    final w = await makeWorld();
    w.reactionApi.createFailures.add(
      const ReactionFailure(
        statusCode: 400,
        code: 'ALREADY_REACTED',
        message: 'already reacted',
        kind: ReactionErrorKind.success,
      ),
    );
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );

    w.gate.set(true);
    await w.sync.drain();

    expect(
      (await w.reactions.find(row.id))!.state,
      PendingReactionState.sent.wire,
    );
    expect(w.reactionApi.createCount, 1);
    await w.db.close();
  });

  test('remove は delete を呼び、NOT_REACTED も成功', () async {
    final w = await makeWorld();
    w.reactionApi.deleteFailures.add(
      const ReactionFailure(
        statusCode: 400,
        code: 'NOT_REACTED',
        message: 'not reacted',
        kind: ReactionErrorKind.success,
      ),
    );
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.remove,
    );

    w.gate.set(true);
    await w.sync.drain();

    expect(
      (await w.reactions.find(row.id))!.state,
      PendingReactionState.sent.wire,
    );
    expect(w.reactionApi.calls.single['op'], 'delete');
    expect(w.reactionApi.calls.single.containsKey('reaction'), isFalse);
    await w.db.close();
  });

  test('NO_SUCH_NOTE は再試行せず failed にし、同期失敗を出す', () async {
    final w = await makeWorld();
    w.reactionApi.createFailures.add(
      const ReactionFailure(
        statusCode: 400,
        code: 'NO_SUCH_NOTE',
        message: 'no such note',
        kind: ReactionErrorKind.permanent,
      ),
    );
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );

    w.gate.set(true);
    await w.sync.drain();

    final after = (await w.reactions.find(row.id))!;
    expect(after.state, PendingReactionState.failed.wire);
    expect(after.attemptCount, 1);
    expect(after.nextAttemptAt, isNull);
    expect(after.lastErrorCode, 'NO_SUCH_NOTE');
    expect(w.reactionApi.calls, hasLength(1));

    final shown = w.notifier.shown.where(
      (n) => n.id == NotificationIds.syncFailure,
    );
    expect(shown, hasLength(1));
    expect(shown.single.channel, LocalNotificationChannel.stow);
    expect(shown.single.title, 'リアクションできませんでした');
    await w.db.close();
  });

  test('429 は queued に戻してバックオフし、時刻が来たら再送する', () async {
    final w = await makeWorld();
    w.reactionApi.createFailures.add(
      const ReactionFailure(
        statusCode: 429,
        code: 'RATE_LIMIT_EXCEEDED',
        message: 'too many requests',
      ),
    );
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );

    w.gate.set(true);
    await w.sync.drain();

    var after = (await w.reactions.find(row.id))!;
    expect(after.state, PendingReactionState.queued.wire);
    expect(after.attemptCount, 1);
    expect(after.lastErrorCode, 'RATE_LIMIT_EXCEEDED');
    // 5 秒 ±20%。
    final wait = after.nextAttemptAt! - w.clock.millisecondsSinceEpoch;
    expect(wait, inInclusiveRange(4000, 6000));

    w.clock = w.clock.add(const Duration(seconds: 7));
    await w.sync.drain();

    after = (await w.reactions.find(row.id))!;
    expect(after.state, PendingReactionState.sent.wire);
    expect(w.reactionApi.calls, hasLength(2));
    await w.db.close();
  });

  test('401 は blocked にし、そのアカウントの下書きもリアクションも止める', () async {
    final w = await makeWorld();
    final first = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );
    w.clock = w.clock.add(const Duration(milliseconds: 1));
    final second = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n2',
      operation: ReactionOperation.add,
      reaction: '❤️',
    );
    w.reactionApi.createFailures.add(
      const ReactionFailure(
        statusCode: 401,
        message: '認証が切れています',
        kind: ReactionErrorKind.auth,
      ),
    );

    w.gate.set(true);
    await w.sync.drain();

    expect(
      (await w.reactions.find(first.id))!.state,
      PendingReactionState.blocked.wire,
    );
    expect(
      (await w.reactions.find(second.id))!.state,
      PendingReactionState.queued.wire,
    );
    expect(w.reactionApi.calls, hasLength(1));

    // 同じアカウントの下書きも手を出さない。
    final draft = await w.drafts.create(accountId: 'a1', text: '送らない');
    await w.sync.enqueue(draft.id);
    await w.sync.drain();
    expect((await w.drafts.find(draft.id))!.state, DraftState.queued.wire);
    expect(w.notes.calls, isEmpty);

    // 再認証できたとして、手動の再試行からは流れる。
    await w.sync.retryReaction(first.id);
    await w.sync.drain();

    expect(
      (await w.reactions.find(first.id))!.state,
      PendingReactionState.sent.wire,
    );
    expect(
      (await w.reactions.find(second.id))!.state,
      PendingReactionState.sent.wire,
    );
    expect((await w.drafts.find(draft.id))!.state, DraftState.sent.wire);
    expect(w.reactionApi.createCount, 2);
    await w.db.close();
  });

  test('5 回失敗したら failed にして諦め、通知を 1 通出す', () async {
    final w = await makeWorld();
    for (var i = 0; i < 5; i++) {
      w.reactionApi.createFailures.add(
        const ReactionFailure(statusCode: 500, message: 'たいちょうふりょう'),
      );
    }
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );

    w.gate.set(true);
    await w.sync.drain();
    for (var i = 0; i < 4; i++) {
      w.clock = w.clock.add(const Duration(minutes: 20));
      await w.sync.drain();
    }

    final after = (await w.reactions.find(row.id))!;
    expect(after.state, PendingReactionState.failed.wire);
    expect(after.attemptCount, 5);
    expect(after.nextAttemptAt, isNull);
    expect(w.reactionApi.calls, hasLength(5));

    final shown = w.notifier.shown.where(
      (n) => n.id == NotificationIds.syncFailure,
    );
    expect(shown, hasLength(1));
    expect(shown.single.title, 'リアクションできませんでした');
    await w.db.close();
  });

  test('replace は delete → create。create が落ちても replace のまま再試行する', () async {
    final w = await makeWorld();
    w.reactionApi.createFailures.add(
      const ReactionFailure(statusCode: 500, message: 'たいちょうふりょう'),
    );
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.replace,
      reaction: '❤️',
    );

    w.gate.set(true);
    await w.sync.drain();

    expect(w.reactionApi.calls.map((c) => c['op']), ['delete', 'create']);
    var after = (await w.reactions.find(row.id))!;
    expect(after.state, PendingReactionState.queued.wire);
    expect(after.operation, ReactionOperation.replace.wire);
    expect(after.reaction, '❤️');
    expect(after.attemptCount, 1);

    w.clock = w.clock.add(const Duration(seconds: 7));
    await w.sync.drain();

    expect(w.reactionApi.calls.map((c) => c['op']), [
      'delete',
      'create',
      'delete',
      'create',
    ]);
    after = (await w.reactions.find(row.id))!;
    expect(after.state, PendingReactionState.sent.wire);
    await w.db.close();
  });

  test('下書きを先に送り、リアクションは 1 件ずつ 1 秒あける', () async {
    final w = await makeWorld();
    final draft = await w.drafts.create(accountId: 'a1', text: '先に送る');
    await w.sync.enqueue(draft.id);
    await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );
    w.clock = w.clock.add(const Duration(milliseconds: 1));
    await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n2',
      operation: ReactionOperation.add,
      reaction: '❤️',
    );

    w.gate.set(true);
    await w.sync.drain();

    expect(w.journal, ['note', 'reaction:n1', 'reaction:n2']);
    expect(
      w.sleeps.where((d) => d == const Duration(seconds: 1)),
      hasLength(2),
    );
    await w.db.close();
  });

  test('取り消した行は送らない。同じノートに積み直せる', () async {
    final w = await makeWorld();
    final canceled = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );
    await w.sync.cancelReaction(canceled.id);

    w.gate.set(true);
    await w.sync.drain();
    expect(w.reactionApi.calls, isEmpty);
    expect(
      (await w.reactions.find(canceled.id))!.state,
      PendingReactionState.canceled.wire,
    );

    // canceled は一意制約の対象外なので、新しい行として積める。
    final again = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '❤️',
    );
    expect(again.id, isNot(canceled.id));
    await w.sync.drain();

    expect(
      (await w.reactions.find(again.id))!.state,
      PendingReactionState.sent.wire,
    );
    expect(w.reactionApi.calls.single['reaction'], '❤️');
    await w.db.close();
  });

  test('起動時に sending のまま残った行を queued に戻す', () async {
    final w = await makeWorld();
    final row = await w.sync.enqueueReaction(
      accountId: 'a1',
      noteId: 'n1',
      operation: ReactionOperation.add,
      reaction: '👍',
    );
    await (w.db.update(w.db.pendingReactions)
          ..where((t) => t.id.equals(row.id)))
        .write(const PendingReactionsCompanion(state: Value('sending')));

    await w.sync.start();

    expect(
      (await w.reactions.find(row.id))!.state,
      PendingReactionState.queued.wire,
    );
    expect(w.reactionApi.calls, isEmpty);
    await w.db.close();
  });

  group('同じノートへの指示は 1 行に畳む', () {
    test('add の上に add は狙いの差し替え。同じなら何もしない', () async {
      final w = await makeWorld();
      final first = await w.reactions.enqueue(
        accountId: 'a1',
        noteId: 'n1',
        operation: ReactionOperation.add,
        reaction: '👍',
      );
      final second = await w.reactions.enqueue(
        accountId: 'a1',
        noteId: 'n1',
        operation: ReactionOperation.add,
        reaction: '❤️',
      );
      expect(second.id, first.id);
      expect(second.operation, ReactionOperation.add.wire);
      expect(second.reaction, '❤️');

      final third = await w.reactions.enqueue(
        accountId: 'a1',
        noteId: 'n1',
        operation: ReactionOperation.add,
        reaction: '❤️',
      );
      expect(third.updatedAt, second.updatedAt);
      expect(await w.reactions.listFor('a1'), hasLength(1));
      await w.db.close();
    });

    test('add 待ちに remove は remove、remove 待ちに add は replace', () async {
      final w = await makeWorld();
      await w.reactions.enqueue(
        accountId: 'a1',
        noteId: 'n1',
        operation: ReactionOperation.add,
        reaction: '👍',
      );
      final removed = await w.reactions.enqueue(
        accountId: 'a1',
        noteId: 'n1',
        operation: ReactionOperation.remove,
      );
      expect(removed.operation, ReactionOperation.remove.wire);
      expect(removed.reaction, isNull);

      final readded = await w.reactions.enqueue(
        accountId: 'a1',
        noteId: 'n1',
        operation: ReactionOperation.add,
        reaction: '🎉',
      );
      expect(readded.operation, ReactionOperation.replace.wire);
      expect(readded.reaction, '🎉');
      expect(await w.reactions.listFor('a1'), hasLength(1));
      await w.db.close();
    });

    test('取り消していない行は (accountId, noteId) で一意', () async {
      final w = await makeWorld();
      await w.reactions.enqueue(
        accountId: 'a1',
        noteId: 'n1',
        operation: ReactionOperation.add,
        reaction: '👍',
      );

      await expectLater(
        w.db
            .into(w.db.pendingReactions)
            .insert(
              PendingReactionsCompanion.insert(
                id: 'dup',
                accountId: 'a1',
                noteId: 'n1',
                state: PendingReactionState.queued.wire,
                createdAt: 1,
                updatedAt: 1,
              ),
            ),
        throwsA(anything),
      );
      await w.db.close();
    });
  });
}
