import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/infrastructure/misskey/notification_api.dart';

import 'support/fakes.dart';

void main() {
  test('POST 本文は markAsRead を false で固定し、範囲は ms で渡す', () {
    final body = notificationRequestBody(
      token: 'secret',
      includeTypes: const ['reaction', 'reply', 'quote'],
      limit: 30,
      sinceDate: 1000,
      untilDate: 2000,
      untilId: 'n-1',
    );

    expect(body['markAsRead'], false);
    expect(body['includeTypes'], ['reaction', 'reply', 'quote']);
    expect(body['limit'], 30);
    expect(body['sinceDate'], 1000);
    expect(body['untilDate'], 2000);
    expect(body['untilId'], 'n-1');
  });

  test('範囲外のキーは送らない', () {
    final body = notificationRequestBody(
      token: 'secret',
      includeTypes: const ['reaction'],
      limit: 30,
    );

    expect(body.containsKey('sinceDate'), isFalse);
    expect(body.containsKey('untilDate'), isFalse);
    expect(body.containsKey('untilId'), isFalse);
  });

  test('myNoteId は reaction が note.id、reply が replyId、quote が renoteId', () {
    expect(
      MisskeyNotification.fromJson(notificationJson(id: 'r', noteId: 'my-note'))
          .myNoteId,
      'my-note',
    );
    expect(
      MisskeyNotification.fromJson(
        notificationJson(
          id: 'r2',
          type: 'reply',
          noteId: 'child',
          replyId: 'my-note',
        ),
      ).myNoteId,
      'my-note',
    );
    expect(
      MisskeyNotification.fromJson(
        notificationJson(
          id: 'q',
          type: 'quote',
          noteId: 'child',
          renoteId: 'my-note',
        ),
      ).myNoteId,
      'my-note',
    );
  });

  test('reply / quote でも親が無ければ myNoteId は null', () {
    expect(
      MisskeyNotification.fromJson(
        notificationJson(id: 'r3', type: 'reply', noteId: 'child'),
      ).myNoteId,
      isNull,
    );
    expect(
      MisskeyNotification.fromJson(
        notificationJson(id: 'q3', type: 'quote', noteId: 'child'),
      ).myNoteId,
      isNull,
    );
  });

  test('対象外の型は myNoteId を持たない', () {
    expect(
      MisskeyNotification.fromJson(
        notificationJson(id: 'm', type: 'mention', noteId: 'child'),
      ).myNoteId,
      isNull,
    );
  });

  test('createdAt は ISO 文字列から ms に直し、payload は生のまま残す', () {
    final notification = MisskeyNotification.fromJson(
      notificationJson(
        id: 'r',
        noteId: 'my-note',
        createdAtIso: '2026-01-02T03:04:05.000Z',
      ),
    );

    expect(
      notification.createdAt,
      DateTime.utc(2026, 1, 2, 3, 4, 5).millisecondsSinceEpoch,
    );
    expect(notification.raw['id'], 'r');
    expect(notification.reaction, '👍');
  });

  test('id / type / createdAt が欠けた行は読めないので例外にする', () {
    expect(
      () => MisskeyNotification.fromJson({'type': 'reaction'}),
      throwsA(isA<FormatException>()),
    );
    expect(
      () =>
          MisskeyNotification.fromJson({'id': 'x', 'createdAt': '2026-01-01'}),
      throwsA(isA<FormatException>()),
    );
    expect(
      () => MisskeyNotification.fromJson({'id': 'x', 'type': 'reaction'}),
      throwsA(isA<FormatException>()),
    );
  });
}
