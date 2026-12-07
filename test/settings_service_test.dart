import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
