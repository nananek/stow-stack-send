import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/domain/relation.dart';

/// リアクター 1 人ぶん。モードの判定だけを見たいので、小さい見本を作る。
class Actor {
  const Actor(this.userId);
  final String userId;
}

const _mutual = RelationSnapshot(
  userId: 'u1',
  isFollowing: true,
  isFollowed: true,
);
const _followingOnly = RelationSnapshot(userId: 'u2', isFollowing: true);
const _followedOnly = RelationSnapshot(userId: 'u3', isFollowed: true);
const _stranger = RelationSnapshot(userId: 'u4');
const _blocking = RelationSnapshot(
  userId: 'u5',
  isFollowing: true,
  isFollowed: true,
  isBlocking: true,
);
const _blockedBy = RelationSnapshot(
  userId: 'u6',
  isFollowing: true,
  isFollowed: true,
  isBlocked: true,
);

void main() {
  test('既定は mutual で、相互フォローだけを出す', () {
    expect(ReactionDisplayPolicy.fromWire(null), ReactionDisplayPolicy.mutual);
    expect(ReactionDisplayPolicy.fromWire('unknown').wire, 'mutual');

    expect(_visible(ReactionDisplayPolicy.mutual, _mutual), isTrue);
    expect(_visible(ReactionDisplayPolicy.mutual, _followingOnly), isFalse);
    expect(_visible(ReactionDisplayPolicy.mutual, _followedOnly), isFalse);
    expect(_visible(ReactionDisplayPolicy.mutual, _stranger), isFalse);
  });

  test('following は自分がフォローしている相手だけ', () {
    expect(_visible(ReactionDisplayPolicy.following, _mutual), isTrue);
    expect(_visible(ReactionDisplayPolicy.following, _followingOnly), isTrue);
    expect(_visible(ReactionDisplayPolicy.following, _followedOnly), isFalse);
    expect(_visible(ReactionDisplayPolicy.following, _stranger), isFalse);
  });

  test('followed はフォロワーだけ', () {
    expect(_visible(ReactionDisplayPolicy.followed, _mutual), isTrue);
    expect(_visible(ReactionDisplayPolicy.followed, _followedOnly), isTrue);
    expect(_visible(ReactionDisplayPolicy.followed, _followingOnly), isFalse);
    expect(_visible(ReactionDisplayPolicy.followed, _stranger), isFalse);
  });

  test('any はどちらかがフォローしていれば出す', () {
    expect(_visible(ReactionDisplayPolicy.any, _mutual), isTrue);
    expect(_visible(ReactionDisplayPolicy.any, _followingOnly), isTrue);
    expect(_visible(ReactionDisplayPolicy.any, _followedOnly), isTrue);
    expect(_visible(ReactionDisplayPolicy.any, _stranger), isFalse);
  });

  test('all は関係なしに出す', () {
    for (final relation in [_mutual, _followingOnly, _stranger]) {
      expect(_visible(ReactionDisplayPolicy.all, relation), isTrue);
    }
  });

  test('ブロックはモードに関係なく常に除外する', () {
    for (final policy in ReactionDisplayPolicy.values) {
      final byMe = judgeReaction(policy: policy, relation: _blocking);
      expect(byMe.isVisible, isFalse, reason: '${policy.wire} / isBlocking');
      expect(byMe.hiddenReason, ReactionHiddenReason.blocked);

      final byThem = judgeReaction(policy: policy, relation: _blockedBy);
      expect(byThem.isVisible, isFalse, reason: '${policy.wire} / isBlocked');
      expect(byThem.hiddenReason, ReactionHiddenReason.blocked);
    }
  });

  test('関係が分からないときは all 以外は出さない', () {
    expect(
      judgeReaction(
        policy: ReactionDisplayPolicy.mutual,
        relation: null,
      ).hiddenReason,
      ReactionHiddenReason.unknownRelation,
    );
    expect(
      judgeReaction(
        policy: ReactionDisplayPolicy.all,
        relation: null,
      ).isVisible,
      isTrue,
    );
  });

  test('表示ポリシーは reaction にだけ適用する', () {
    expect(policyAppliesTo('reaction'), isTrue);
    expect(policyAppliesTo('reply'), isFalse);
    expect(policyAppliesTo('quote'), isFalse);
  });

  test('ふるい分けは件数と理由を数え、入力の順を保つ', () {
    final relations = {
      'u1': _mutual,
      'u2': _followingOnly,
      'u3': _followedOnly,
      'u4': _stranger,
      'u5': _blocking,
    };
    final actors = [
      const Actor('u1'),
      const Actor('u2'),
      const Actor('u3'),
      const Actor('u4'),
      const Actor('u5'),
      const Actor('u-unknown'),
    ];

    final result = filterReactions<Actor>(
      policy: ReactionDisplayPolicy.mutual,
      items: actors,
      actorIdOf: (actor) => actor.userId,
      relationOf: (userId) => relations[userId],
    );

    expect(result.visible.map((a) => a.userId), ['u1']);
    expect(result.hiddenCount, 5);
    expect(result.blockedCount, 1);
    expect(result.policyHiddenCount, 3); // u2, u3, u4
    expect(result.unknownCount, 1); // u-unknown
  });

  test('全件非表示でも結果は空のリストで、件数だけが残る', () {
    final result = filterReactions<Actor>(
      policy: ReactionDisplayPolicy.mutual,
      items: const [Actor('u4'), Actor('u5')],
      actorIdOf: (actor) => actor.userId,
      relationOf: (userId) => userId == 'u5' ? _blocking : _stranger,
    );

    expect(result.visible, isEmpty);
    expect(result.hiddenCount, 2);
  });
}

bool _visible(ReactionDisplayPolicy policy, RelationSnapshot relation) =>
    judgeReaction(policy: policy, relation: relation).isVisible;
