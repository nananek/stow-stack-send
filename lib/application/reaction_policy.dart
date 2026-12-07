import 'package:stowstacksend/domain/relation.dart';

/// リアクションを出す条件（design §6.3）。既定は [mutual]。
///
/// `reply` / `quote` は自分宛ての直接的な反応なので、この判定を通さない
/// （[policyAppliesTo]）。サーバー側で落ちるミュート・サスペンド・削除も
/// ここでは扱わない（design §2.3）。
enum ReactionDisplayPolicy {
  mutual('mutual', '相互フォロー'),
  following('following', 'フォロー中'),
  followed('followed', 'フォロワー'),
  any('any', 'どちらかがフォロー'),
  all('all', 'すべて');

  const ReactionDisplayPolicy(this.wire, this.label);

  final String wire;
  final String label;

  static ReactionDisplayPolicy fromWire(String? value) => values.firstWhere(
    (v) => v.wire == value,
    orElse: () => ReactionDisplayPolicy.mutual,
  );

  /// フォロー関係だけを見た条件。ブロックは [judgeReaction] が先に見る。
  bool allows(RelationSnapshot relation) => switch (this) {
    ReactionDisplayPolicy.mutual => relation.isMutual,
    ReactionDisplayPolicy.following => relation.isFollowing,
    ReactionDisplayPolicy.followed => relation.isFollowed,
    ReactionDisplayPolicy.any => relation.isEitherFollow,
    ReactionDisplayPolicy.all => true,
  };
}

/// 表示ポリシーで非表示にした理由（design §6.3 / §9.4 の `hiddenReason`）。
enum ReactionHiddenReason {
  blocked('blocked'),
  notMutual('not_mutual'),
  unknownRelation('unknown_relation');

  const ReactionHiddenReason(this.wire);

  final String wire;
}

/// 1 件の判定結果。
class ReactionVisibility {
  const ReactionVisibility.visible() : isVisible = true, hiddenReason = null;

  const ReactionVisibility.hidden(this.hiddenReason) : isVisible = false;

  final bool isVisible;
  final ReactionHiddenReason? hiddenReason;
}

/// 通知に添える関係の短いラベル（design §6.5）。分からなければ null。
String? relationLabel(RelationSnapshot? relation) {
  if (relation == null) {
    return null;
  }
  if (relation.isMutual) {
    return '相互フォロー';
  }
  if (relation.isFollowing) {
    return 'フォロー中';
  }
  if (relation.isFollowed) {
    return 'フォロワー';
  }
  return null;
}

/// 通知の型に表示ポリシーを適用するか（design §6.3）。
bool policyAppliesTo(String notificationType) => notificationType == 'reaction';

/// 1 件のリアクションを出すか。
///
/// ブロック（向きは問わない）はモードに関係なく常に除外する。
/// 関係が分からないとき（キャッシュも取得もできなかった）は、[all] 以外は
/// 出さない。相互フォローだと言い切れないものを出すと、既定の `mutual` が
/// 意味を失うため。
ReactionVisibility judgeReaction({
  required ReactionDisplayPolicy policy,
  required RelationSnapshot? relation,
}) {
  if (relation == null) {
    return policy == ReactionDisplayPolicy.all
        ? const ReactionVisibility.visible()
        : const ReactionVisibility.hidden(ReactionHiddenReason.unknownRelation);
  }
  if (relation.isBlockedEither) {
    return const ReactionVisibility.hidden(ReactionHiddenReason.blocked);
  }
  if (!policy.allows(relation)) {
    return const ReactionVisibility.hidden(ReactionHiddenReason.notMutual);
  }
  return const ReactionVisibility.visible();
}

/// まとめて判定した結果。
///
/// 非表示にしても通知自体は出すので、件数を数えて「他 N 件は非表示」に使う
/// （design §6.3）。
class ReactionFilterResult<T> {
  const ReactionFilterResult({
    required this.visible,
    required this.hiddenCount,
    required this.blockedCount,
    required this.policyHiddenCount,
    required this.unknownCount,
  });

  /// 出してよいもの。入力の順を保つ。
  final List<T> visible;

  /// 出さなかった件数（ブロック + ポリシー + 関係不明）。
  final int hiddenCount;

  final int blockedCount;

  /// ポリシーに合わなかった件数（`not_mutual`）。
  final int policyHiddenCount;

  /// 関係が分からなかった件数。
  final int unknownCount;
}

/// リアクションを表示ポリシーでふるい分ける。
///
/// 純粋関数。DB も通信も触らない。[actorIdOf] で 1 件から相手の ID を取り、
/// [relationOf] でその ID の関係を引く。
ReactionFilterResult<T> filterReactions<T>({
  required ReactionDisplayPolicy policy,
  required Iterable<T> items,
  required String? Function(T item) actorIdOf,
  required RelationSnapshot? Function(String userId) relationOf,
}) {
  final visible = <T>[];
  var hidden = 0;
  var blocked = 0;
  var policyHidden = 0;
  var unknown = 0;

  for (final item in items) {
    final actorId = actorIdOf(item);
    final relation = actorId == null ? null : relationOf(actorId);
    final verdict = judgeReaction(policy: policy, relation: relation);
    if (verdict.isVisible) {
      visible.add(item);
      continue;
    }
    hidden++;
    switch (verdict.hiddenReason) {
      case ReactionHiddenReason.blocked:
        blocked++;
      case ReactionHiddenReason.notMutual:
        policyHidden++;
      case ReactionHiddenReason.unknownRelation:
        unknown++;
      case null:
        break;
    }
  }

  return ReactionFilterResult<T>(
    visible: visible,
    hiddenCount: hidden,
    blockedCount: blocked,
    policyHiddenCount: policyHidden,
    unknownCount: unknown,
  );
}
