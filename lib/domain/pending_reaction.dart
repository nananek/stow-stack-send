/// リアクションの送信キューの値と規則（design §8.2）。
///
/// 下書きとは別のテーブルに置く。共有するのは Wi-Fi ゲートと
/// `SyncOrchestrator` の順序だけ。
library;

/// 送信キューの操作。
///
/// - [add]: `notes/reactions/create`
/// - [replace]: `notes/reactions/delete` → `notes/reactions/create`
/// - [remove]: `notes/reactions/delete`
enum ReactionOperation {
  add('add'),
  replace('replace'),
  remove('remove');

  const ReactionOperation(this.wire);

  final String wire;

  /// 本文（リアクション）が要るか。`remove` だけは不要。
  bool get requiresReaction => this != ReactionOperation.remove;

  static ReactionOperation fromWire(String? value) => values.firstWhere(
    (v) => v.wire == value,
    orElse: () => ReactionOperation.add,
  );
}

/// リアクションの状態（design §8.2）。
///
/// [blocked] は 401/403。アカウントのキューごと止める。
/// [canceled] はユーザーの取り消し。送らない。
enum PendingReactionState {
  queued('queued', '送信待ち'),
  sending('sending', '送信中'),
  sent('sent', '送信済み'),
  failed('failed', '失敗'),
  blocked('blocked', '要再認証'),
  canceled('canceled', '取り消し');

  const PendingReactionState(this.wire, this.label);

  final String wire;
  final String label;

  static PendingReactionState fromWire(String? value) => values.firstWhere(
    (v) => v.wire == value,
    orElse: () => PendingReactionState.queued,
  );
}

/// 既存の行に新しい指示を重ねた結果。
class ReactionMerge {
  const ReactionMerge({
    required this.operation,
    required this.reaction,
    this.isNoop = false,
  });

  /// 送るものが変わらない（同じリアクションをもう一度 add しただけ）。
  const ReactionMerge.noop()
    : operation = ReactionOperation.add,
      reaction = null,
      isNoop = true;

  final ReactionOperation operation;
  final String? reaction;
  final bool isNoop;
}

/// 同じノートへの指示を 1 行に畳む（design §8.2「1 ユーザー 1 ノート 1 リアクション」）。
///
/// サーバー側の状態は確かめられないので、畳むときは「取り消してから付ける」
/// [ReactionOperation.replace] に寄せる。delete は `NOT_REACTED` を成功として
/// 扱うため、まだ付いていなくても安全に流せる。
ReactionMerge mergeReactionRequest({
  required ReactionOperation existingOperation,
  required String? existingReaction,
  required ReactionOperation operation,
  required String? reaction,
}) {
  // 送ったあとに同じリアクションを add し直すのは、何もしないのと同じ。
  if (existingOperation == ReactionOperation.add &&
      operation == ReactionOperation.add &&
      existingReaction == reaction) {
    return const ReactionMerge.noop();
  }

  if (operation == ReactionOperation.remove) {
    return const ReactionMerge(
      operation: ReactionOperation.remove,
      reaction: null,
    );
  }

  // まだ何も送っていない add に add を重ねるなら、狙いを差し替えるだけ。
  if (existingOperation == ReactionOperation.add &&
      operation == ReactionOperation.add) {
    return ReactionMerge(operation: ReactionOperation.add, reaction: reaction);
  }

  // それ以外は、いったん消してから付ける。remove 待ちに add が来た場合も、
  // サーバーに付いているか分からないので replace が安全。
  return ReactionMerge(
    operation: ReactionOperation.replace,
    reaction: reaction,
  );
}
