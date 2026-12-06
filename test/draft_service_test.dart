import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

Future<void> _addAccount(AppDatabase db, String id) => db
    .into(db.accounts)
    .insert(
      AccountsCompanion.insert(
        id: id,
        host: 'misskey.example',
        userId: 'u-$id',
        username: 'user$id',
        tokenRef: 'ref-$id',
        addedAt: 1,
        isPrimary: const Value(true),
      ),
    );

void main() {
  late AppDatabase db;
  late DraftService drafts;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    drafts = DraftService(db: db);
  });

  tearDown(() => db.close());

  test('作成した下書きは新しい順に並ぶ', () async {
    await _addAccount(db, 'a1');

    final first = await drafts.create(accountId: 'a1', text: 'ひとつめ');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = await drafts.create(
      accountId: 'a1',
      text: 'ふたつめ',
      cw: 'ネタバレ',
      visibility: DraftVisibility.home,
      localOnly: true,
    );

    final list = await drafts.listFor('a1');
    expect(list.map((d) => d.id), [second.id, first.id]);
    expect(list.first.body, 'ふたつめ');
    expect(list.first.cw, 'ネタバレ');
    expect(list.first.visibility, 'home');
    expect(list.first.localOnly, isTrue);
    expect(list.first.state, 'local');
    expect(list.first.createdAt, greaterThan(0));
  });

  test('更新すると本文と更新時刻が変わる。cw を外すと null になる', () async {
    await _addAccount(db, 'a1');
    final draft = await drafts.create(
      accountId: 'a1',
      text: 'before',
      cw: 'cw',
    );

    await drafts.update(
      draft.id,
      text: 'after',
      cw: null,
      visibility: DraftVisibility.followers,
      localOnly: false,
    );

    final updated = (await drafts.find(draft.id))!;
    expect(updated.body, 'after');
    expect(updated.cw, isNull);
    expect(updated.visibility, 'followers');
    expect(updated.updatedAt, greaterThanOrEqualTo(draft.updatedAt));
  });

  test('アカウントごとに分かれ、件数も数えられる', () async {
    await _addAccount(db, 'a1');
    await _addAccount(db, 'a2');
    await drafts.create(accountId: 'a1', text: 'a1 の下書き');
    await drafts.create(accountId: 'a1', text: 'a1 の 2 件目');
    await drafts.create(accountId: 'a2', text: 'a2 の下書き');

    expect((await drafts.listFor('a1')).length, 2);
    expect(await drafts.countFor('a1'), 2);
    expect(await drafts.countFor('a2'), 1);
  });

  test('アカウントを消すと下書きも消える（cascade）', () async {
    await _addAccount(db, 'a1');
    await drafts.create(accountId: 'a1', text: '消える下書き');

    await (db.delete(db.accounts)..where((t) => t.id.equals('a1'))).go();

    expect(await drafts.listFor('a1'), isEmpty);
  });

  test('削除した下書きは一覧から消える', () async {
    await _addAccount(db, 'a1');
    final draft = await drafts.create(accountId: 'a1', text: 'けす');
    await drafts.delete(draft.id);
    expect(await drafts.listFor('a1'), isEmpty);
    expect(await drafts.find(draft.id), isNull);
  });
}
