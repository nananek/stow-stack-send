import 'package:drift/drift.dart';
import 'package:stowstacksend/application/notification_cooldown.dart';
import 'package:stowstacksend/application/reaction_policy.dart';
import 'package:stowstacksend/application/relation_cache.dart';
import 'package:stowstacksend/application/settings_service.dart';
import 'package:stowstacksend/domain/instance_uri.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/note_probe_api.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// プローブの結果がどこから来たか（design §7.3 = B / §7.4 = A）。
enum ProbeNoteSource {
  /// `notes/children`。自分のノートへの返信・引用。
  children,

  /// `users/notes`。リアクターの窓内のノート。
  userNotes,
}

/// 通知に載せる後追いノート 1 件（design §7.6）。
class ProbeNoteHit {
  const ProbeNoteHit({
    required this.noteId,
    required this.authorId,
    required this.createdAt,
    required this.score,
    required this.source,
    this.text,
  });

  final String noteId;

  /// 著者のユーザー ID。リアクションの相手と照合する。
  final String authorId;

  /// ノートの時刻（ms）。`(12 min later)` の計算に使う。
  final int createdAt;

  /// スコア（大きいほど関連が強い）。
  final double score;

  final ProbeNoteSource source;

  final String? text;
}

/// 1 つの自分のノートぶんのプローブ結果（design §7.5 / §7.6）。
class NoteProbeResult {
  const NoteProbeResult({
    required this.myNoteId,
    required this.hits,
    required this.probedUserIds,
  });

  const NoteProbeResult.empty(this.myNoteId)
    : hits = const <ProbeNoteHit>[],
      probedUserIds = const <String>{};

  /// プローブした自分のノート。
  final String myNoteId;

  /// スコア上位 3 件。通知に載せるのはここだけ。
  final List<ProbeNoteHit> hits;

  /// 実際に探したリアクター（表示ポリシーを通った人）。
  ///
  /// 「探したのに無い」と「探していない」を分けるために持つ（design §7.6）。
  final Set<String> probedUserIds;

  /// [userId] のノートのうち、上位 3 件に入ったもの。無ければ null。
  ProbeNoteHit? hitFor(String? userId) {
    if (userId == null) {
      return null;
    }
    for (final hit in hits) {
      if (hit.authorId == userId) {
        return hit;
      }
    }
    return null;
  }

  /// [userId] を探したか。表示ポリシーで非表示にした相手は false。
  bool searchedFor(String? userId) =>
      userId != null && probedUserIds.contains(userId);
}

/// 通知本文に後追いノートを差し込むための読み口。
///
/// [NoteProbeService] が実装し、[NotificationPresenter] が読む。プレゼンタは
/// 通信も DB も触らず、ここに載っている結果だけを使う。
abstract class NoteFollowUpSource {
  /// 直近のプローブ結果。まだ走っていなければ null。
  NoteProbeResult? resultFor(String accountId, String myNoteId);

  /// プローブを走らせたが、通信エラー / 5xx で終わっていない。
  ///
  /// true の間は通知を出さずに待つ（design §6.2 の「プローブ完了も待つ」）。
  /// 次の Wi-Fi で再試行し、成功したら false になる。
  bool isProbePending(String accountId, String myNoteId) => false;
}

/// コーディネータからプローブを回す口。テストではフェイクに差し替える。
abstract class NoteProber {
  /// [account] の未通知リアクションのうち、条件を満たすノートを 1 回探す。
  Future<void> run(AccountRow account);
}

/// 後追いプローブ B → A の実行と統合（design §7.1〜§7.6）。
///
/// - 呼び出し側が Wi-Fi を担保する（このクラスはオフラインを知らない）。
/// - 最初のリアクションから 15 分（かつクールタイム満了）まで待つ。
/// - 成功したら `note_probe_state.probedAt` を立て、二度と走らせない。
/// - 通信エラー / 5xx では立てず、次の Wi-Fi で同じノートを探し直す。
/// - 新しいリアクションが後から来ても再プローブはしない。
class NoteProbeService implements NoteProber, NoteFollowUpSource {
  NoteProbeService({
    required this.db,
    required this.tokens,
    required this.relations,
    required this.settings,
    NoteProbeApi? api,
    DateTime Function()? now,
    this.allowInsecureLocal = false,
    this.mutedUserIds = const <String>{},
    this.window = const Duration(hours: 24),
    this.childrenLimit = 10,
    this.userNotesLimit = 3,
    this.maxHits = 3,
  }) : _api = api ?? MisskeyNoteProbeApi(),
       _now = now ?? DateTime.now;

  final AppDatabase db;
  final TokenStore tokens;
  final RelationCache relations;
  final SettingsService settings;
  final NoteProbeApi _api;
  final DateTime Function() _now;

  /// 開発時にだけ、ループバックへの平文 http を許す。
  final bool allowInsecureLocal;

  /// ミュート済みユーザー（design §7.5 の 7）。
  ///
  /// TODO(M6+): `users/relation` はミュートを返さない（design §9.6）ため、
  /// 取得元がまだ無い。いまは呼び出し側が渡した集合だけを見る。
  final Set<String> mutedUserIds;

  /// 窓の上限（design §7.2）。
  final Duration window;

  /// プローブ B の `limit`（design §7.3）。
  final int childrenLimit;

  /// プローブ A の `limit`（design §7.4）。
  final int userNotesLimit;

  /// 通知に載せる件数（design §7.6）。
  final int maxHits;

  /// `accountId:myNoteId` → 直近の結果。プレゼンタはこれを読むだけ。
  ///
  /// TODO(M6+): `note_cache`（design §9.7）に永続化する。いまはプロセス内だけ
  /// なので、再起動をまたいだ通知の更新には追記が付かない。
  final Map<String, NoteProbeResult> _results = <String, NoteProbeResult>{};

  /// 走らせたが 5xx・通信断で終わっていないノート。次の Wi-Fi で再試行する。
  final Set<String> _pendingKeys = <String>{};

  static String _key(String accountId, String myNoteId) =>
      '$accountId\u0000$myNoteId';

  @override
  NoteProbeResult? resultFor(String accountId, String myNoteId) =>
      _results[_key(accountId, myNoteId)];

  @override
  bool isProbePending(String accountId, String myNoteId) =>
      _pendingKeys.contains(_key(accountId, myNoteId));

  @override
  Future<void> run(AccountRow account) async {
    if (!await settings.reactionsEnabled()) {
      return;
    }
    final now = _now().millisecondsSinceEpoch;
    final pending = await _probeCandidates(account.id);
    if (pending.isEmpty) {
      return;
    }

    final byNote = <String, List<NotificationRow>>{};
    for (final row in pending) {
      final myNoteId = row.myNoteId;
      if (myNoteId == null) {
        continue;
      }
      byNote.putIfAbsent(myNoteId, () => <NotificationRow>[]).add(row);
    }
    if (byNote.isEmpty) {
      return;
    }

    final token = await tokens.read(account.tokenRef);
    if (token == null || token.isEmpty) {
      return;
    }
    final base = instanceBaseUri(
      account.host,
      allowInsecureLocal: allowInsecureLocal,
    );
    final policy = await settings.reactionDisplayPolicy();
    final cooldownAt = cooldownUntil(
      lastPostedAt: account.lastPostedAt,
      cooldownUntilCache: account.cooldownUntil,
    );

    for (final entry in byNote.entries) {
      try {
        await _probeNote(
          account: account,
          base: base,
          token: token,
          policy: policy,
          cooldownAt: cooldownAt,
          now: now,
          myNoteId: entry.key,
          rows: entry.value,
        );
      } on NoteProbeException catch (e) {
        // 5xx・通信断。probedAt を立てず、次の Wi-Fi でやり直す。
        if (e.isRetryable) {
          continue;
        }
        // 4xx などは同じリクエストを繰り返しても変わらない。無限再試行を
        // 避けるため、このノートは探し済みにして次へ進む。
        _pendingKeys.remove(_key(account.id, entry.key));
        await _markProbed(account.id, entry.key, now);
      }
    }
  }

  Future<void> _probeNote({
    required AccountRow account,
    required Uri base,
    required String token,
    required ReactionDisplayPolicy policy,
    required int cooldownAt,
    required int now,
    required String myNoteId,
    required List<NotificationRow> rows,
  }) async {
    if (await _alreadyProbed(account.id, myNoteId)) {
      return;
    }

    final firstReactionAt = rows
        .map((row) => row.createdAt)
        .reduce((a, b) => a < b ? a : b);
    final readyAt = noteNotificationReadyAt(
      earliestEventAt: firstReactionAt,
      cooldownUntilAt: cooldownAt,
    );
    if (!isNotificationReady(now: now, readyAt: readyAt)) {
      return;
    }

    // リアクターを表示ポリシーで絞る（design §7.5 の 2）。
    final actorIds = <String>{
      for (final row in rows)
        if (row.userId != null) row.userId!,
    };
    final resolved = await relations.resolve(
      account: account,
      userIds: actorIds,
      allowNetwork: true,
    );
    final filtered = filterReactions<NotificationRow>(
      policy: policy,
      items: rows,
      actorIdOf: (row) => row.userId,
      relationOf: (userId) => resolved[userId],
    );

    final visible = <String, int>{};
    for (final row in filtered.visible) {
      final userId = row.userId;
      if (userId == null) {
        continue;
      }
      final existing = visible[userId];
      if (existing == null || row.createdAt < existing) {
        visible[userId] = row.createdAt;
      }
    }
    if (visible.isEmpty) {
      // 探す相手がいない。走査を繰り返さないよう探し済みにする。
      _pendingKeys.remove(_key(account.id, myNoteId));
      await _markProbed(account.id, myNoteId, now);
      _results[_key(account.id, myNoteId)] = NoteProbeResult.empty(myNoteId);
      return;
    }

    // ここから先で失敗したら、通知はプローブ完了を待つ（design §6.2）。
    _pendingKeys.add(_key(account.id, myNoteId));

    final since = firstReactionAt;
    var until = firstReactionAt + window.inMilliseconds;
    if (until > now) {
      until = now;
    }
    final myNoteUrl = _noteUrl(base, myNoteId);

    // B: 自分のノートへの返信・引用を 1 回で引く（design §7.3）。
    final candidates = <String, _Candidate>{};
    final foundByChildren = <String>{};
    final children = await _api.children(
      base: base,
      token: token,
      noteId: myNoteId,
      sinceDate: since,
      untilDate: until,
      limit: childrenLimit,
    );
    for (final note in children) {
      if (!visible.containsKey(note.userId)) {
        // 著者がリアクターでない子ノートは捨てる（design §7.5 の 4）。
        continue;
      }
      foundByChildren.add(note.userId);
      _addCandidate(
        candidates,
        _candidateOf(
          note,
          account: account,
          myNoteId: myNoteId,
          myNoteUrl: myNoteUrl,
          since: since,
          source: ProbeNoteSource.children,
        ),
      );
    }

    // A: B で見つからなかったリアクターだけ（design §7.5 の 5）。
    //
    // TODO(M6+): リアクターが多いときの A の回数制御と間隔（design §7.7）。
    // いまは 1 人 1 回・`limit: 3` だけで、上限やレート制限は掛けていない。
    for (final userId in visible.keys) {
      if (foundByChildren.contains(userId)) {
        continue;
      }
      try {
        final notes = await _api.userNotes(
          base: base,
          token: token,
          userId: userId,
          sinceDate: since,
          untilDate: until,
          limit: userNotesLimit,
        );
        for (final note in notes) {
          _addCandidate(
            candidates,
            _candidateOf(
              note,
              account: account,
              myNoteId: myNoteId,
              myNoteUrl: myNoteUrl,
              since: since,
              source: ProbeNoteSource.userNotes,
            ),
          );
        }
      } on NoteProbeException catch (e) {
        if (e.isRetryable) {
          rethrow;
        }
        // ブロック・非公開などは空配列と同じ扱い（design §7.4）。
        continue;
      }
    }

    // フィルタと重複排除（design §7.5 の 6〜7）。
    final seen = await _seenNoteIds(account.id, candidates.keys);
    final kept = <String, _Candidate>{};
    for (final entry in candidates.entries) {
      final candidate = entry.value;
      if (candidate.note.userId == account.userId) {
        continue; // 自分のノート
      }
      if (candidate.note.isPureRenote) {
        continue; // 純粋Renote
      }
      if (mutedUserIds.contains(candidate.note.userId)) {
        continue; // ミュート済み
      }
      if (seen.contains(candidate.note.id)) {
        continue; // 別のノートのプローブで既に拾った
      }
      kept[entry.key] = candidate;
    }

    // 拾ったノートは、通知に載らなくても seen に残す。次のプローブで
    // 同じノートを別の自分のノートに二重で載せないため。
    await _recordSeen(account.id, kept.keys, now);

    final sorted = kept.values.toList()
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) {
          return byScore;
        }
        final byNew = b.note.createdAt.compareTo(a.note.createdAt);
        if (byNew != 0) {
          return byNew;
        }
        return a.note.id.compareTo(b.note.id);
      });
    final hits = [
      for (final candidate in sorted.take(maxHits))
        ProbeNoteHit(
          noteId: candidate.note.id,
          authorId: candidate.note.userId,
          createdAt: candidate.note.createdAt,
          score: candidate.score,
          source: candidate.source,
          text: candidate.note.text,
        ),
    ];

    _pendingKeys.remove(_key(account.id, myNoteId));
    await _markProbed(account.id, myNoteId, now);
    _results[_key(account.id, myNoteId)] = NoteProbeResult(
      myNoteId: myNoteId,
      hits: List<ProbeNoteHit>.unmodifiable(hits),
      probedUserIds: Set<String>.unmodifiable(visible.keys),
    );
  }

  _Candidate _candidateOf(
    ProbeNote note, {
    required AccountRow account,
    required String myNoteId,
    required String myNoteUrl,
    required int since,
    required ProbeNoteSource source,
  }) => _Candidate(
    note: note,
    source: source,
    score: scoreProbeNote(
      note: note,
      source: source,
      myNoteId: myNoteId,
      myUserId: account.userId,
      myNoteUrl: myNoteUrl,
      since: since,
    ),
  );

  void _addCandidate(Map<String, _Candidate> candidates, _Candidate candidate) {
    final existing = candidates[candidate.note.id];
    if (existing == null || candidate.score > existing.score) {
      candidates[candidate.note.id] = candidate;
    }
  }

  Future<bool> _alreadyProbed(String accountId, String myNoteId) async {
    final row =
        await (db.select(db.noteProbeStates)..where(
              (t) =>
                  t.accountId.equals(accountId) & t.myNoteId.equals(myNoteId),
            ))
            .getSingleOrNull();
    return row != null;
  }

  Future<void> _markProbed(String accountId, String myNoteId, int now) async {
    await db
        .into(db.noteProbeStates)
        .insertOnConflictUpdate(
          NoteProbeStatesCompanion.insert(
            accountId: accountId,
            myNoteId: myNoteId,
            probedAt: now,
          ),
        );
  }

  /// まだプローブしていない自分のノートのリアクション。
  ///
  /// `notifiedAt` では絞らない。オフラインで 15 分が過ぎて通知だけ先に出た
  /// 場合でも、Wi-Fi が戻ったときにプローブを 1 回走らせるため。
  Future<List<NotificationRow>> _probeCandidates(String accountId) async {
    final probed = await (db.select(
      db.noteProbeStates,
    )..where((t) => t.accountId.equals(accountId))).get();
    final done = {for (final row in probed) row.myNoteId};
    final rows =
        await (db.select(db.notifications)..where(
              (t) => t.accountId.equals(accountId) & t.type.equals('reaction'),
            ))
            .get();
    return [
      for (final row in rows)
        if (row.myNoteId != null && !done.contains(row.myNoteId)) row,
    ];
  }

  Future<Set<String>> _seenNoteIds(
    String accountId,
    Iterable<String> noteIds,
  ) async {
    final ids = noteIds.where((id) => id.isNotEmpty).toSet();
    if (ids.isEmpty) {
      return <String>{};
    }
    final rows = await (db.select(
      db.seenNotes,
    )..where((t) => t.accountId.equals(accountId) & t.noteId.isIn(ids))).get();
    return {for (final row in rows) row.noteId};
  }

  Future<void> _recordSeen(
    String accountId,
    Iterable<String> noteIds,
    int now,
  ) async {
    for (final noteId in noteIds) {
      await db
          .into(db.seenNotes)
          .insertOnConflictUpdate(
            SeenNotesCompanion.insert(
              accountId: accountId,
              noteId: noteId,
              firstSeenAt: now,
            ),
          );
    }
  }

  static String _noteUrl(Uri base, String noteId) {
    final uri = Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      pathSegments: [
        ...base.pathSegments.where((s) => s.isNotEmpty),
        'notes',
        noteId,
      ],
    );
    return uri.toString();
  }
}

/// スコア計算（design §7.6）。純粋関数。
///
/// - 引用Renote（B）: +100
/// - 返信（B）: +80
/// - 自分へのメンション、または自分のノート URL: +60
/// - 同じスレッド: +40
/// - 経過: `max(0, 24 - 時間) * 2`
double scoreProbeNote({
  required ProbeNote note,
  required ProbeNoteSource source,
  required String myNoteId,
  required String myUserId,
  required String myNoteUrl,
  required int since,
}) {
  var score = 0.0;
  final isQuote = note.renoteId == myNoteId;
  final isReply = note.replyId == myNoteId;

  if (source == ProbeNoteSource.children) {
    if (isQuote) {
      score += 100;
    }
    if (isReply) {
      score += 80;
    }
  }
  if (note.mentions.contains(myUserId) ||
      (note.text != null && note.text!.contains(myNoteUrl))) {
    score += 60;
  }
  if (isQuote || isReply || note.threadId == myNoteId) {
    score += 40;
  }

  final hours = (note.createdAt - since) / Duration.millisecondsPerHour;
  final remaining = 24 - hours;
  final elapsed = remaining < 0 ? 0.0 : (remaining > 24 ? 24.0 : remaining);
  score += elapsed * 2;
  return score;
}

class _Candidate {
  const _Candidate({
    required this.note,
    required this.source,
    required this.score,
  });

  final ProbeNote note;
  final ProbeNoteSource source;
  final double score;
}
