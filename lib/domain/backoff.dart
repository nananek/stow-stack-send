import 'dart:math';

/// 再試行までの待ち時間（design §3.5）。
///
/// `5 秒 → 15 秒 → 1 分 → 5 分 → 15 分`。ジッターを入れて、同時刻に
/// 詰まった複数件が一斉に再送しないようにする。
const retryDelays = <Duration>[
  Duration(seconds: 5),
  Duration(seconds: 15),
  Duration(minutes: 1),
  Duration(minutes: 5),
  Duration(minutes: 15),
];

/// これを超えたら `failed`。design §3.5 の「5 回失敗で failed」。
const maxSendAttempts = 5;

/// [failures] 回目の失敗のあとの待ち時間。1 始まり。
///
/// [jitter] は ±20% の幅で揺らす。テストでは 0 を渡して固定する。
Duration retryDelay(int failures, {Random? random, double jitter = 0.2}) {
  final base = retryDelays[(failures - 1).clamp(0, retryDelays.length - 1)];
  if (jitter <= 0) {
    return base;
  }
  final r = (random ?? Random()).nextDouble(); // 0..1
  final factor = 1 - jitter + 2 * jitter * r;
  return Duration(microseconds: (base.inMicroseconds * factor).round());
}
