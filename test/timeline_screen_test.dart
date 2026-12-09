import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/application/timeline_controller.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/timeline_api.dart';
import 'package:stowstacksend/presentation/timeline_screen.dart';

import 'support/fakes.dart';

class _FakeTimelineApi extends TimelineApi {
  _FakeTimelineApi(this.pages);

  final List<List<TimelineNote>> pages;
  final List<String?> untilIds = [];

  @override
  Future<List<TimelineNote>> userNotes({
    required Uri base,
    required String token,
    required String userId,
    int limit = 20,
    String? untilId,
  }) async {
    untilIds.add(untilId);
    if (untilId == null) {
      return pages.isEmpty ? const [] : pages.first;
    }
    // 2 ページ目以降は「前のページの最後の id」で返す。
    final index = pages.indexWhere((page) => page.isNotEmpty && page.first.id == untilId);
    final next = index >= 0 ? index + 1 : 1;
    return next < pages.length ? pages[next] : const [];
  }
}

TimelineNote _note(String id, String? text, {Map<String, String> emojis = const {}}) {
  return TimelineNote(
    id: id,
    text: text,
    createdAt: DateTime(2026, 12, 7, 12).millisecondsSinceEpoch,
    emojis: emojis,
  );
}

Future<AccountRow> _seed(AppDatabase db) async {
  final tokens = MemoryTokenStore();
  await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
  await tokens.write('ref-a1', 'token-a1');
  return (db.select(db.accounts)..where((t) => t.id.equals('a1'))).getSingle();
}

/// 送った本文をそのまま覚えるアダプタ（`withFiles` を送っていないことの確認用）。
class _RecordingAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = options.data;
    if (data is Map) {
      bodies.add(Map<String, dynamic>.from(data));
    }
    return ResponseBody.fromString('[]', 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('自分のノートを新しい順に出し、絵文字も画像になる', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final account = await _seed(db);

    final controller = TimelineController(
      account: account,
      tokens: MemoryTokenStore()..write('ref-a1', 'token-a1'),
      api: _FakeTimelineApi([
        [
          _note(
            'n1',
            'こんばんは :blobcat:',
            emojis: {'blobcat': 'https://example.invalid/blobcat.png'},
          ),
          _note('n2', 'ふたつめ'),
        ],
      ]),
    );

    await tester.pumpWidget(
      MaterialApp(home: TimelineScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('ふたつめ'), findsOneWidget);
    expect(find.textContaining('こんばんは'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            (w.image as NetworkImage).url ==
                'https://example.invalid/blobcat.png',
      ),
      findsOneWidget,
    );
  });

  testWidgets('下まで辿ると続きを取る', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final account = await _seed(db);

    final api = _FakeTimelineApi([
      [_note('n1', '1 件目'), _note('n2', '2 件目')],
      [_note('n3', '3 件目')],
    ]);
    final controller = TimelineController(
      account: account,
      tokens: MemoryTokenStore()..write('ref-a1', 'token-a1'),
      api: api,
      pageSize: 2,
    );

    await tester.pumpWidget(
      MaterialApp(home: TimelineScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 件目'), findsNothing);

    controller.loadMore();
    await tester.pumpAndSettle();

    expect(find.text('3 件目'), findsOneWidget);
    expect(api.untilIds, [null, 'n2']);
  });

  testWidgets('取れなければエラーを出す', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final account = await _seed(db);

    final controller = TimelineController(
      account: account,
      tokens: MemoryTokenStore()..write('ref-a1', 'token-a1'),
      api: _FailingApi(),
    );

    await tester.pumpWidget(
      MaterialApp(home: TimelineScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('タイムラインを取れませんでした'), findsOneWidget);
  });

  test('タイムラインは withFiles を送らない（テキストだけのノートも返す）', () async {
    final dio = Dio();
    final adapter = _RecordingAdapter();
    dio.httpClientAdapter = adapter;

    await TimelineApi(dio: dio).userNotes(
      base: Uri.parse('https://misskey.example'),
      token: 'tok',
      userId: 'u1',
    );

    expect(adapter.bodies, hasLength(1));
    expect(adapter.bodies.single.containsKey('withFiles'), isFalse);
    expect(adapter.bodies.single['userId'], 'u1');
  });
}

class _FailingApi extends TimelineApi {
  @override
  Future<List<TimelineNote>> userNotes({
    required Uri base,
    required String token,
    required String userId,
    int limit = 20,
    String? untilId,
  }) async {
    throw StateError('boom');
  }
}
