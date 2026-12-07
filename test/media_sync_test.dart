import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/sync_orchestrator.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/media/image_compressor.dart';
import 'package:stowstacksend/infrastructure/misskey/drive_api.dart';

import 'support/fakes.dart';

/// 写真つき送信のテスト用の世界。時刻と sleep を握る。
class MediaWorld {
  MediaWorld({
    required this.db,
    required this.drafts,
    required this.accounts,
    required this.gate,
    required this.api,
    required this.fileApi,
    required this.compressor,
    required this.tokens,
    required this.events,
  });

  final AppDatabase db;
  final DraftService drafts;
  final AccountService accounts;
  final FakeNetworkGate gate;
  final FakeNoteApi api;
  final FakeDriveFileApi fileApi;
  final FakeImageCompressor compressor;
  final MemoryTokenStore tokens;

  /// 実際に起きた順序（`upload:<path>` / `note`）。
  final List<String> events;

  late final SyncOrchestrator sync;
  final List<Duration> sleeps = [];
  DateTime clock = DateTime(2026, 1, 1, 12);
}

Future<MediaWorld> makeMediaWorld() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final tokens = MemoryTokenStore();
  final accounts = AccountService(db: db, tokens: tokens);
  final drafts = DraftService(db: db);
  final gate = FakeNetworkGate(wifi: true);
  final events = <String>[];
  final api = FakeNoteApi(onCreate: () => events.add('note'));
  final fileApi = FakeDriveFileApi(
    onUpload: (path) => events.add('upload:$path'),
  );
  final compressor = FakeImageCompressor();
  await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);

  final world = MediaWorld(
    db: db,
    drafts: drafts,
    accounts: accounts,
    gate: gate,
    api: api,
    fileApi: fileApi,
    compressor: compressor,
    tokens: tokens,
    events: events,
  );
  world.sync = SyncOrchestrator(
    drafts: drafts,
    accounts: accounts,
    gate: gate,
    tokens: tokens,
    api: api,
    fileApi: fileApi,
    compressor: compressor,
    sleep: (d) async => world.sleeps.add(d),
    now: () => world.clock,
    random: Random(7),
  );
  return world;
}

DraftMedia _photo(String path, {bool sensitive = false, String? alt}) =>
    DraftMedia(
      localPath: path,
      mime: 'image/jpeg',
      isSensitive: sensitive,
      alt: alt,
    );

void main() {
  test('未アップロードの写真を上げ、即座に fileId を書き戻してから notes/create', () async {
    final w = await makeMediaWorld();
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '写真つき',
      media: [
        _photo('/photos/a.jpg', sensitive: true, alt: 'ねこ'),
        _photo('/photos/b.jpg'),
      ],
    );

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    // 上げた順、最後にノート。
    expect(w.events, [
      'upload:compressed-/photos/a.jpg',
      'upload:compressed-/photos/b.jpg',
      'note',
    ]);
    expect(w.api.calls.single['fileIds'], ['file-1', 'file-2']);
    expect(w.fileApi.calls[0]['isSensitive'], true);
    expect(w.fileApi.calls[0]['alt'], 'ねこ');
    expect(w.fileApi.calls[1]['isSensitive'], false);
    expect(w.fileApi.calls[1]['alt'], isNull);
    expect(w.fileApi.calls[0]['mime'], 'image/jpeg');

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.sent.wire);
    final media = DraftMedia.decodeList(row.mediaJson);
    expect(media.map((m) => m.driveFileId), ['file-1', 'file-2']);
    await w.db.close();
  });

  test('1 枚失敗しても成功分の fileId は残り、再試行で上げ直さない', () async {
    final w = await makeMediaWorld();
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '3 枚',
      media: [
        _photo('/photos/a.jpg'),
        _photo('/photos/b.jpg'),
        _photo('/photos/c.jpg'),
      ],
    );
    w.fileApi.failuresByPath['compressed-/photos/b.jpg'] =
        const DriveUploadException(statusCode: 503, message: '混んでいます');

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    // ノートは作らない。失敗した下書きは queued に戻る。
    expect(w.api.calls, isEmpty);
    var row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.queued.wire);
    expect(row.attemptCount, 1);
    var media = DraftMedia.decodeList(row.mediaJson);
    expect(media[0].driveFileId, 'file-1');
    expect(media[1].driveFileId, isNull);
    expect(media[2].driveFileId, isNull);

    // バックオフが明けたら、残りだけ上げる。
    w.fileApi.failuresByPath.clear();
    w.clock = w.clock.add(const Duration(minutes: 2));
    await w.sync.drain();

    row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.sent.wire);
    media = DraftMedia.decodeList(row.mediaJson);
    expect(media.map((m) => m.driveFileId), ['file-1', 'file-2', 'file-3']);
    expect(
      w.fileApi.calls.map((c) => c['path']),
      [
        'compressed-/photos/a.jpg', // 1 回目
        'compressed-/photos/b.jpg', // 1 回目（失敗）
        'compressed-/photos/b.jpg', // 2 回目
        'compressed-/photos/c.jpg', // 2 回目
      ],
    );
    expect(w.api.calls.single['fileIds'], ['file-1', 'file-2', 'file-3']);
    await w.db.close();
  });

  test('アップロードの 401 は blocked にし、ノートを作らない', () async {
    final w = await makeMediaWorld();
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '認証切れ',
      media: [_photo('/photos/a.jpg')],
    );
    w.fileApi.failuresByPath['compressed-/photos/a.jpg'] =
        const DriveUploadException(statusCode: 401, message: '認証が切れています');

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.blocked.wire);
    expect(row.lastErrorCode, 'HTTP_401');
    expect(w.api.calls, isEmpty);
    expect(w.events, ['upload:compressed-/photos/a.jpg']);
    await w.db.close();
  });

  test('圧縮できない写真は再試行せず failed（アップロードしない）', () async {
    final w = await makeMediaWorld();
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '壊れた写真',
      media: [_photo('/photos/broken.jpg')],
    );
    w.compressor.failuresByPath['/photos/broken.jpg'] =
        const MediaCompressionException('画像が見つかりません');

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.failed.wire);
    expect(row.lastErrorCode, 'MEDIA_COMPRESS');
    expect(w.fileApi.calls, isEmpty);
    expect(w.api.calls, isEmpty);
    await w.db.close();
  });

  test('17 枚保存しても 16 枚までしか送らない', () async {
    final w = await makeMediaWorld();
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '盛りすぎ',
      media: [for (var i = 0; i < 17; i++) _photo('/photos/$i.jpg')],
    );
    expect(DraftMedia.decodeList(draft.mediaJson), hasLength(16));

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    expect(w.fileApi.calls, hasLength(16));
    final row = (await w.drafts.find(draft.id))!;
    expect(row.state, DraftState.sent.wire);
    expect(w.api.calls.single['fileIds'], hasLength(16));
    await w.db.close();
  });

  test('全枚すでに fileId があれば上げ直さず、そのまま notes/create', () async {
    final w = await makeMediaWorld();
    final draft = await w.drafts.create(
      accountId: 'a1',
      text: '上げ済み',
      media: [
        _photo('/photos/a.jpg').copyWith(driveFileId: 'file-9'),
        _photo('/photos/b.jpg').copyWith(driveFileId: 'file-10'),
      ],
    );

    await w.sync.enqueue(draft.id);
    await w.sync.drain();

    expect(w.fileApi.calls, isEmpty);
    expect(w.compressor.calls, isEmpty);
    expect(w.api.calls.single['fileIds'], ['file-9', 'file-10']);
    await w.db.close();
  });
}
