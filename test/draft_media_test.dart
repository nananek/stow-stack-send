import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/draft_service.dart';
import 'package:stowstacksend/domain/draft.dart';
import 'package:stowstacksend/domain/draft_media.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

import 'support/fakes.dart';

DraftMedia _photo(String path, {String? id, bool sensitive = false, String? alt}) =>
    DraftMedia(
      localPath: path,
      mime: 'image/png',
      driveFileId: id,
      isSensitive: sensitive,
      alt: alt,
    );

void main() {
  test('mediaJson は全項目を往復し、順番を保つ', () {
    final source = [
      _photo('/media/a.png', id: 'f1', sensitive: true, alt: 'ねこ'),
      _photo('/media/b.png'),
      _photo('/media/c.png', alt: '  '),
    ];

    final json = DraftMedia.encodeList(source);
    final decoded = DraftMedia.decodeList(json);

    expect(decoded, hasLength(3));
    expect(decoded[0].localPath, '/media/a.png');
    expect(decoded[0].mime, 'image/png');
    expect(decoded[0].driveFileId, 'f1');
    expect(decoded[0].isSensitive, isTrue);
    expect(decoded[0].alt, 'ねこ');

    expect(decoded[1].driveFileId, isNull);
    expect(decoded[1].isSensitive, isFalse);
    expect(decoded[1].alt, isNull);

    // 空白だけの alt は保存しない。
    expect(decoded[2].alt, isNull);
  });

  test('未アップロードとアップロード済みを区別する', () {
    expect(_photo('/a.jpg').toJson().containsKey('driveFileId'), isFalse);
    expect(_photo('/a.jpg', id: 'f1').isUploaded, isTrue);
    expect(_photo('/a.jpg').isUploaded, isFalse);
  });

  test('壊れた mediaJson は空リストとして読む', () {
    expect(DraftMedia.decodeList('not json'), isEmpty);
    expect(DraftMedia.decodeList('{"localPath":"x"}'), isEmpty);
    expect(DraftMedia.decodeList('[{"localPath":"/a.jpg"}]'), isEmpty);
    expect(
      DraftMedia.decodeList('[{"localPath":"/a.jpg","mime":"image/jpeg"}, 3]'),
      hasLength(1),
    );
  });

  test('上限 16 枚を超えた分は捨てる', () {
    final many = [for (var i = 0; i < 20; i++) _photo('/p/$i.jpg')];

    expect(DraftMedia.decodeList(DraftMedia.encodeList(many)), hasLength(16));
    expect(DraftMedia.appendWithinLimit(many.take(10).toList(), many.skip(10)),
        hasLength(16));
    expect(DraftMedia.remainingSlots(0), 16);
    expect(DraftMedia.remainingSlots(15), 1);
    expect(DraftMedia.remainingSlots(16), 0);
    expect(DraftMedia.remainingSlots(20), 0);
  });

  test('下書きに写真を保存し、fileId の書き戻しで updatedAt は変えない', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final drafts = DraftService(db: db);
    await seedAccount(db, id: 'a1');

    final created = await drafts.create(
      accountId: 'a1',
      text: '写真',
      media: [_photo('/media/a.png'), _photo('/media/b.png')],
    );
    expect(DraftMedia.decodeList(created.mediaJson), hasLength(2));

    final before = created.updatedAt;
    await drafts.saveMedia(
      created.id,
      [
        _photo('/media/a.png', id: 'file-1'),
        _photo('/media/b.png'),
      ],
    );

    final updated = (await drafts.find(created.id))!;
    final media = DraftMedia.decodeList(updated.mediaJson);
    expect(media[0].driveFileId, 'file-1');
    expect(media[1].driveFileId, isNull);
    expect(updated.updatedAt, before);
    await db.close();
  });

  test('本文だけの更新では写真を消さない', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final drafts = DraftService(db: db);
    await seedAccount(db, id: 'a1');

    final created = await drafts.create(
      accountId: 'a1',
      media: [_photo('/media/a.png')],
    );
    await drafts.update(
      created.id,
      text: 'あとから本文',
      visibility: DraftVisibility.home,
      localOnly: false,
    );

    final updated = (await drafts.find(created.id))!;
    expect(DraftMedia.decodeList(updated.mediaJson), hasLength(1));
    await db.close();
  });
}
