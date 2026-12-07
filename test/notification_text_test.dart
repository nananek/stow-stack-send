import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/domain/notification_text.dart';

void main() {
  test('返信・引用を先に、リアクションを後に並べる', () {
    final text = buildNotificationText(
      events: const [
        NotificationEvent.reaction(
          actorHandle: '@alice@example.com',
          text: '👍',
          relationLabel: '相互フォロー',
        ),
        NotificationEvent.quote(
          actorHandle: '@carol@example.com',
          text: '引用の本文',
        ),
        NotificationEvent.reply(actorHandle: '@bob@example.com', text: '返信の本文'),
      ],
    );

    expect(text.privacy, NotificationPrivacy.normal);
    expect(text.lines, hasLength(3));
    expect(text.lines[0], startsWith('↩ @bob@example.com'));
    expect(text.lines[0], contains('返信の本文'));
    expect(text.lines[1], startsWith('❝ @carol@example.com'));
    expect(text.lines[1], contains('引用の本文'));
    expect(text.lines[2], startsWith('♥ @alice@example.com 👍'));
    expect(text.lines[2], contains('相互フォロー'));
    expect(text.visibleEventCount, 3);
    expect(text.title, '3 件の反応');
  });

  test('返信・引用もリアクションも 3 件まで。超過は「ほか N 件」', () {
    final text = buildNotificationText(
      events: [
        for (var i = 0; i < 5; i++)
          NotificationEvent.reply(
            actorHandle: '@r$i@example.com',
            text: '返信 $i',
          ),
        for (var i = 0; i < 5; i++)
          NotificationEvent.reaction(
            actorHandle: '@a$i@example.com',
            text: '👍',
          ),
      ],
    );

    // 返信 3 + ほか 2 件 + リアクション 3 + ほか 2 件。
    expect(text.lines, hasLength(8));
    expect(text.lines.where((line) => line.startsWith('↩')), hasLength(3));
    expect(text.lines.where((line) => line.startsWith('♥')), hasLength(3));
    expect(text.lines.where((line) => line == 'ほか 2 件'), hasLength(2));
    expect(text.visibleEventCount, 10);
    expect(text.title, '10 件の反応');
  });

  test('全件非表示でも通知は出し、件数だけを残す', () {
    final text = buildNotificationText(
      events: const [],
      hiddenReactionCount: 3,
    );

    expect(text.hasAnything, isTrue);
    expect(text.hasVisibleEvents, isFalse);
    expect(text.title, '3 件の反応');
    expect(text.body, 'ほか 3 件のリアクションは非表示');
    expect(text.hiddenReactionCount, 3);
    expect(text.privacy, NotificationPrivacy.normal);
  });

  test('CW 付きは本文を CW だけにし、ロック画面向けにする', () {
    final text = buildNotificationText(
      events: const [
        NotificationEvent.reply(
          actorHandle: '@bob@example.com',
          text: 'ネタバレを含む返信',
        ),
      ],
      contentWarning: 'ネタバレ',
    );

    expect(text.privacy, NotificationPrivacy.cw);
    expect(text.body, 'ネタバレ');
    expect(text.lines, ['ネタバレ']);
    expect(text.body, isNot(contains('ネタバレを含む返信')));
    expect(text.contentWarning, 'ネタバレ');
  });

  test('返信自体が CW なら本文を伏せる', () {
    final text = buildNotificationText(
      events: const [
        NotificationEvent.quote(
          actorHandle: '@carol@example.com',
          text: '伏せる本文',
          contentWarning: '長文',
        ),
      ],
    );

    expect(text.lines.single, contains('（CW）'));
    expect(text.lines.single, isNot(contains('伏せる本文')));
  });

  test('プローブの追記をリアクションの直後に出し、無ければ「追記なし」', () {
    const base = 1700000000000;
    final text = buildNotificationText(
      events: const [
        NotificationEvent.reaction(
          actorHandle: '@alice@example.com',
          text: '👍',
          createdAt: base,
          followUpText: 'あの話おもしろかった',
          followUpAt: base + 12 * 60000,
          followUpSearched: true,
        ),
        NotificationEvent.reaction(
          actorHandle: '@dave@example.com',
          text: '👍',
          createdAt: base,
          followUpSearched: true,
        ),
      ],
    );

    expect(text.lines, hasLength(4));
    expect(text.lines[0], startsWith('♥ @alice@example.com 👍'));
    expect(text.lines[1], '  → "あの話おもしろかった" (12 min later)');
    expect(text.lines[2], startsWith('♥ @dave@example.com 👍'));
    expect(text.lines[3], '  ・追記なし');
    expect(text.body, contains('→ "あの話おもしろかった" (12 min later)'));
    expect(text.visibleEventCount, 2);
  });

  test('プローブを走らせていないリアクションには追記を出さない', () {
    final text = buildNotificationText(
      events: const [
        NotificationEvent.reaction(
          actorHandle: '@alice@example.com',
          text: '👍',
        ),
      ],
    );

    expect(text.lines, hasLength(1));
    expect(text.body, isNot(contains('→')));
    expect(text.body, isNot(contains('追記なし')));
  });

  test('何も無ければ空', () {
    final text = buildNotificationText(events: const []);
    expect(text.hasAnything, isFalse);
    expect(text.isEmpty, isTrue);
    expect(text.body, isEmpty);
  });
}
