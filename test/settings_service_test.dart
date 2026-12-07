import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

void main() {
  late AppDatabase db;
  late SettingsService settings;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    settings = SettingsService(db);
  });

  tearDown(() => db.close());

  test('未保存なら公開', () async {
    expect(await settings.defaultVisibility(), DraftVisibility.public);
  });

  test('ローカル限定は既定でオフ、変えた値が残る', () async {
    expect(await settings.defaultLocalOnly(), isFalse);
    await settings.setDefaultLocalOnly(value: true);
    expect(await settings.defaultLocalOnly(), isTrue);
  });

  test('変えた値が残る', () async {
    await settings.setDefaultVisibility(DraftVisibility.followers);
    expect(await settings.defaultVisibility(), DraftVisibility.followers);

    await settings.setDefaultVisibility(DraftVisibility.home);
    expect(await settings.defaultVisibility(), DraftVisibility.home);
  });

  test('通知の既定値はオン・相互フォロー・下書きスタックはオン', () async {
    expect(await settings.reactionsEnabled(), isTrue);
    expect(
      await settings.reactionDisplayPolicy(),
      ReactionDisplayPolicy.mutual,
    );
    expect(await settings.draftStackEnabled(), isTrue);
  });

  test('通知の設定を変えた値が残る', () async {
    await settings.setReactionsEnabled(value: false);
    await settings.setReactionDisplayPolicy(ReactionDisplayPolicy.following);
    await settings.setDraftStackEnabled(value: false);

    expect(await settings.reactionsEnabled(), isFalse);
    expect(
      await settings.reactionDisplayPolicy(),
      ReactionDisplayPolicy.following,
    );
    expect(await settings.draftStackEnabled(), isFalse);
  });
}
