import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/account_service.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/application/home_controller.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

import 'support/fakes.dart';

void main() {
  late AppDatabase db;
  late MemoryTokenStore tokens;
  late AccountService accounts;
  late DraftService drafts;
  late HomeController home;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tokens = MemoryTokenStore();
    await seedAccount(db, id: 'a1', tokenRef: 'ref-a1', tokens: tokens);
    accounts = AccountService(db: db, tokens: tokens);
    drafts = DraftService(db: db);
    home = HomeController(accounts, drafts);
    await home.load();
  });

  tearDown(() => db.close());

  test('返信の下書きは replyId つき・本文は空で一覧に出る', () async {
    final draft = await home.createReplyDraft('note-parent');

    expect(draft.replyId, 'note-parent');
    expect(draft.body, isEmpty);
    expect(draft.state, DraftState.local.wire);
    expect(draft.accountId, 'a1');

    expect(home.drafts.map((d) => d.id), contains(draft.id));
    final listed = home.drafts.singleWhere((d) => d.id == draft.id);
    expect(listed.replyId, 'note-parent');
  });

  test('アカウントが無ければ返信の下書きは作れない', () async {
    await (db.delete(db.accounts)..where((t) => t.id.equals('a1'))).go();
    await home.load();

    expect(
      () => home.createReplyDraft('note-parent'),
      throwsA(isA<StateError>()),
    );
  });
}
