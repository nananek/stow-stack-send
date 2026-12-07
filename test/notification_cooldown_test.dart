import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/notification_cooldown.dart';

void main() {
  const minute = 60000;

  test('lastPostedAt とキャッシュの大きい方を採る', () {
    expect(
      cooldownUntil(lastPostedAt: 1000, cooldownUntilCache: 2000),
      1000 + reactionCooldown.inMilliseconds,
    );
    expect(
      cooldownUntil(lastPostedAt: 5000, cooldownUntilCache: 9000000),
      9000000,
    );
    expect(cooldownUntil(), 0);
  });

  test('ちょうど満了した時刻は出してよい', () {
    expect(isNotificationReady(now: 1000, readyAt: 1000), isTrue);
  });

  test('1ms でも手前なら待つ', () {
    expect(isNotificationReady(now: 999, readyAt: 1000), isFalse);
  });

  test('earliestEventAt から 15 分と cooldownUntil の大きい方', () {
    expect(
      noteNotificationReadyAt(earliestEventAt: 1000, cooldownUntilAt: 0),
      1000 + reactionCooldown.inMilliseconds,
    );
    expect(
      noteNotificationReadyAt(
        earliestEventAt: 1000,
        cooldownUntilAt: 1000 + 30 * minute,
      ),
      1000 + 30 * minute,
    );
  });

  test('最初の反応からちょうど 15 分で満了する', () {
    final earliest = 1700000000000;
    final readyAt = noteNotificationReadyAt(
      earliestEventAt: earliest,
      cooldownUntilAt: 0,
    );

    expect(isNotificationReady(now: readyAt, readyAt: readyAt), isTrue);
    expect(isNotificationReady(now: readyAt - 1, readyAt: readyAt), isFalse);
  });
}
