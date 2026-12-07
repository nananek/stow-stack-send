/// 相手とのフォロー関係（design §6.4）。
///
/// `users/relation` は 1 人でも配列を返す。4 つの真偽値だけ読めば足りるので、
/// ここでも自前の型にする（`misskey_dart` の `Relation` は全フィールドを要求する）。
class RelationSnapshot {
  const RelationSnapshot({
    required this.userId,
    this.isFollowing = false,
    this.isFollowed = false,
    this.isBlocking = false,
    this.isBlocked = false,
    this.cachedAt,
  });

  /// `users/relation` の 1 要素。`id` が無いものは読めないので例外にする。
  factory RelationSnapshot.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('users/relation returned a user without id');
    }
    return RelationSnapshot(
      userId: id,
      isFollowing: json['isFollowing'] == true,
      isFollowed: json['isFollowed'] == true,
      isBlocking: json['isBlocking'] == true,
      isBlocked: json['isBlocked'] == true,
    );
  }

  final String userId;

  /// 自分が相手をフォローしている。
  final bool isFollowing;

  /// 相手が自分をフォローしている。
  final bool isFollowed;

  /// 自分が相手をブロックしている。
  final bool isBlocking;

  /// 相手が自分をブロックしている。
  final bool isBlocked;

  /// 取得した時刻（ms）。キャッシュから読んだときだけ入る。
  final int? cachedAt;

  bool get isMutual => isFollowing && isFollowed;

  bool get isEitherFollow => isFollowing || isFollowed;

  /// 向きはどちらでも、ブロックしていれば表示しない（design §6.3）。
  bool get isBlockedEither => isBlocking || isBlocked;

  RelationSnapshot withCachedAt(int value) => RelationSnapshot(
    userId: userId,
    isFollowing: isFollowing,
    isFollowed: isFollowed,
    isBlocking: isBlocking,
    isBlocked: isBlocked,
    cachedAt: value,
  );
}
