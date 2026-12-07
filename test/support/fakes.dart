import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:stowstacksend/domain/network_gate.dart';
import 'package:stowstacksend/domain/relation.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/media/image_compressor.dart';
import 'package:stowstacksend/infrastructure/misskey/drive_api.dart';
import 'package:stowstacksend/infrastructure/misskey/note_api.dart';
import 'package:stowstacksend/infrastructure/misskey/note_probe_api.dart';
import 'package:stowstacksend/infrastructure/misskey/notification_api.dart';
import 'package:stowstacksend/infrastructure/misskey/reaction_api.dart';
import 'package:stowstacksend/infrastructure/misskey/relation_api.dart';
import 'package:stowstacksend/infrastructure/notify/local_notifier.dart';
import 'package:stowstacksend/infrastructure/secure/token_store.dart';

/// テスト用の回線判定。`set` で任意のタイミングで切り替える。
class FakeNetworkGate implements NetworkGate {
  FakeNetworkGate({bool wifi = false}) : _available = wifi;

  bool _available;
  final _controller = StreamController<bool>.broadcast();
  int startCount = 0;

  @override
  bool get isWifiAvailable => _available;

  @override
  Stream<bool> get changes => _controller.stream;

  void set(bool value) {
    _available = value;
    if (!_controller.isClosed) {
      _controller.add(value);
    }
  }

  @override
  Future<void> start() async {
    startCount++;
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}

class MemoryTokenStore implements TokenStore {
  final Map<String, String> values = {};

  @override
  Future<void> write(String ref, String token) async => values[ref] = token;

  @override
  Future<String?> read(String ref) async => values[ref];

  @override
  Future<void> delete(String ref) async => values.remove(ref);
}

/// 出した通知を覚えておく [LocalNotifier]。プラグインは触らない。
class RecordingNotifier implements LocalNotifier {
  final List<LocalNotification> shown = [];
  final List<int> cancelled = [];
  void Function(String? payload)? onTap;

  @override
  Future<void> initialize({void Function(String? payload)? onTap}) async {
    this.onTap = onTap;
  }

  @override
  Future<void> show(LocalNotification notification) async {
    shown.add(notification);
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
  }
}

/// `notes/create` のフェイク。
///
/// [failures] に積んだ順に失敗する。空なら成功して `note-<n>` を返す。
class FakeNoteApi implements NoteCreateApi {
  FakeNoteApi({this.onCreate});

  /// 呼ばれた瞬間に走る。送信順序の確認に使う。
  final void Function()? onCreate;

  final List<NoteCreateException> failures = [];
  final List<Map<String, Object?>> calls = [];

  /// セットすると、この Completer が完了するまで送信を止める（競合の再現用）。
  Completer<void>? hold;

  int _serial = 0;

  @override
  Future<String> createNote({
    required Uri base,
    required String token,
    required String text,
    String? cw,
    required String visibility,
    required bool localOnly,
    String? replyId,
    String? renoteId,
    List<String> fileIds = const <String>[],
  }) async {
    calls.add({
      'base': base.toString(),
      'token': token,
      'text': text,
      'cw': cw,
      'visibility': visibility,
      'localOnly': localOnly,
      'replyId': replyId,
      'renoteId': renoteId,
      'fileIds': List<String>.of(fileIds),
    });
    onCreate?.call();
    final held = hold;
    if (held != null) {
      await held.future;
    }
    if (failures.isNotEmpty) {
      throw failures.removeAt(0);
    }
    _serial++;
    return 'note-$_serial';
  }
}

/// `drive/files/create` のフェイク。
///
/// [failuresByPath] に入っているパスは失敗する。テストが消せば次の試行で通る。
class FakeDriveFileApi implements DriveFileApi {
  FakeDriveFileApi({this.onUpload});

  /// 呼ばれた瞬間に走る。送信順序の確認に使う。
  final void Function(String path)? onUpload;

  final Map<String, DriveUploadException> failuresByPath = {};
  final List<Map<String, Object?>> calls = [];

  /// セットすると、この Completer が完了するまでアップロードを止める。
  Completer<void>? hold;

  int _serial = 0;

  @override
  Future<String> uploadFile({
    required Uri base,
    required String token,
    required String path,
    required String mime,
    bool isSensitive = false,
    String? alt,
  }) async {
    calls.add({
      'base': base.toString(),
      'token': token,
      'path': path,
      'mime': mime,
      'isSensitive': isSensitive,
      'alt': alt,
    });
    onUpload?.call(path);
    final held = hold;
    if (held != null) {
      await held.future;
    }
    final failure = failuresByPath[path];
    if (failure != null) {
      throw failure;
    }
    _serial++;
    return 'file-$_serial';
  }
}

/// `notes/reactions/create` / `delete` のフェイク。
///
/// API の約束どおり、`ReactionErrorKind.success`（`ALREADY_REACTED` /
/// `NOT_REACTED`）は例外にせず成功として返す。
class FakeReactionApi implements ReactionApi {
  FakeReactionApi({this.onCreate, this.onDelete, this.journal});

  /// 呼ばれた瞬間に走る。送信順序の確認に使う。
  final void Function(String noteId, String? reaction)? onCreate;
  final void Function(String noteId)? onDelete;

  /// 下書きとリアクションを 1 本の並びに記録したいときに渡す。
  final List<String>? journal;

  final List<Map<String, Object?>> calls = [];

  /// 次の create / delete 呼び出しで、積んだ順に失敗する。
  final List<ReactionFailure> createFailures = [];
  final List<ReactionFailure> deleteFailures = [];

  /// セットすると、この Completer が完了するまで止める（競合の再現用）。
  Completer<void>? hold;

  int createCount = 0;
  int deleteCount = 0;

  @override
  Future<void> create({
    required Uri base,
    required String token,
    required String noteId,
    required String reaction,
  }) async {
    calls.add({
      'op': 'create',
      'base': base.toString(),
      'token': token,
      'noteId': noteId,
      'reaction': reaction,
    });
    journal?.add('reaction:$noteId');
    onCreate?.call(noteId, reaction);
    await _wait();
    final failure = createFailures.isEmpty ? null : createFailures.removeAt(0);
    if (failure != null && failure.kind != ReactionErrorKind.success) {
      throw failure;
    }
    createCount++;
  }

  @override
  Future<void> delete({
    required Uri base,
    required String token,
    required String noteId,
  }) async {
    calls.add({
      'op': 'delete',
      'base': base.toString(),
      'token': token,
      'noteId': noteId,
    });
    journal?.add('unreaction:$noteId');
    onDelete?.call(noteId);
    await _wait();
    final failure = deleteFailures.isEmpty ? null : deleteFailures.removeAt(0);
    if (failure != null && failure.kind != ReactionErrorKind.success) {
      throw failure;
    }
    deleteCount++;
  }

  Future<void> _wait() async {
    final held = hold;
    if (held != null) {
      await held.future;
    }
  }
}

/// 圧縮のフェイク。何も変換せず、パスと MIME をそのまま返す。
class FakeImageCompressor implements ImageCompressor {
  final List<String> calls = [];

  /// 入っているパスは圧縮に失敗する。
  final Map<String, MediaCompressionException> failuresByPath = {};

  @override
  Future<CompressedImage> compress(
    String path, {
    int maxDimension = 2048,
    int quality = 85,
  }) async {
    calls.add(path);
    final failure = failuresByPath[path];
    if (failure != null) {
      throw failure;
    }
    return CompressedImage(path: 'compressed-$path', mime: 'image/jpeg');
  }
}

/// アカウント 1 件を、トークン付きで作る。
Future<void> seedAccount(
  AppDatabase db, {
  required String id,
  String host = 'misskey.example',
  String tokenRef = 'ref',
  String token = 'token',
  MemoryTokenStore? tokens,
  bool primary = true,
  int? lastNotificationFetchedAt,
}) async {
  await db
      .into(db.accounts)
      .insert(
        AccountsCompanion.insert(
          id: id,
          host: host,
          userId: 'u-$id',
          username: 'user$id',
          tokenRef: tokenRef,
          addedAt: 1,
          isPrimary: Value(primary),
          lastNotificationFetchedAt: Value(lastNotificationFetchedAt),
        ),
      );
  if (tokens != null) {
    await tokens.write(tokenRef, token);
  }
}

/// `i/notifications` の 1 件を組み立てる。`createdAt` はミリ秒で渡す。
Map<String, dynamic> notificationJson({
  required String id,
  String type = 'reaction',
  String userId = 'u1',
  String? username,
  String? host,
  String? noteId,
  String? replyId,
  String? renoteId,
  String? reaction = '👍',
  String? text,
  String? cw,
  int createdAt = 1700000000000,
  String? createdAtIso,
}) {
  return <String, dynamic>{
    'id': id,
    'type': type,
    'createdAt':
        createdAtIso ??
        DateTime.fromMillisecondsSinceEpoch(
          createdAt,
          isUtc: true,
        ).toIso8601String(),
    'user': <String, dynamic>{
      'id': userId,
      'username': ?username,
      'host': ?host,
    },
    'note': <String, dynamic>{
      'id': ?noteId,
      'replyId': ?replyId,
      'renoteId': ?renoteId,
      'text': ?text,
      'cw': ?cw,
    },
    'reaction': ?reaction,
  };
}

/// [notificationJson] を [MisskeyNotification] にしたもの。
MisskeyNotification fakeNotification({
  required String id,
  String type = 'reaction',
  String userId = 'u1',
  String? noteId,
  String? replyId,
  String? renoteId,
  String? reaction = '👍',
  int createdAt = 1700000000000,
}) => MisskeyNotification.fromJson(
  notificationJson(
    id: id,
    type: type,
    userId: userId,
    noteId: noteId,
    replyId: replyId,
    renoteId: renoteId,
    reaction: reaction,
    createdAt: createdAt,
  ),
);

/// `i/notifications` のフェイク。
///
/// [pages] に積んだ順に 1 ページずつ返す。尽きたら空を返す（＝ページング終了）。
class FakeNotificationApi implements NotificationApi {
  final List<Map<String, Object?>> calls = [];
  final List<List<MisskeyNotification>> pages = [];

  /// セットすると、この回数目（1 始まり）の呼び出しで [failWith] を投げる。
  int? failOnCall;
  Object failWith = const NotificationFetchException(message: '失敗');

  @override
  Future<List<MisskeyNotification>> fetch({
    required Uri base,
    required String token,
    required List<String> includeTypes,
    required int limit,
    int? sinceDate,
    int? untilDate,
    String? untilId,
  }) async {
    calls.add({
      'base': base.toString(),
      'token': token,
      'includeTypes': List<String>.of(includeTypes),
      'limit': limit,
      'sinceDate': sinceDate,
      'untilDate': untilDate,
      'untilId': untilId,
    });
    if (failOnCall == calls.length) {
      throw failWith;
    }
    return pages.isEmpty ? const <MisskeyNotification>[] : pages.removeAt(0);
  }
}

/// `users/relation` のフェイク。[data] に無い相手は「取れなかった」扱い。
class FakeRelationApi implements RelationApi {
  final List<String> oneCalls = [];
  final List<List<String>> manyCalls = [];
  final Map<String, RelationSnapshot> data = {};

  /// セットすると毎回これを投げる（オフライン・5xx の再現）。
  Object? failWith;

  @override
  Future<RelationSnapshot?> one({
    required Uri base,
    required String token,
    required String userId,
  }) async {
    oneCalls.add(userId);
    final error = failWith;
    if (error != null) {
      throw error;
    }
    return data[userId];
  }

  @override
  Future<List<RelationSnapshot>> many({
    required Uri base,
    required String token,
    required List<String> userIds,
  }) async {
    manyCalls.add(List<String>.of(userIds));
    final error = failWith;
    if (error != null) {
      throw error;
    }
    return [for (final id in userIds) ?data[id]];
  }
}

/// プローブが読むノートを組み立てる。
ProbeNote probeNote({
  required String id,
  required String userId,
  required int createdAt,
  String? text,
  String? cw,
  String? replyId,
  String? renoteId,
  String? threadId,
  List<String> mentions = const <String>[],
}) => ProbeNote(
  id: id,
  userId: userId,
  createdAt: createdAt,
  text: text,
  contentWarning: cw,
  replyId: replyId,
  renoteId: renoteId,
  threadId: threadId,
  mentions: mentions,
);

/// `notes/children` と `users/notes` のフェイク。
///
/// 呼ばれた順を [order] に残す（B → A の順序の確認用）。[childrenByNote] /
/// [notesByUser] に無いキーは空配列を返す。
class FakeNoteProbeApi implements NoteProbeApi {
  final List<Map<String, Object?>> childrenCalls = [];
  final List<Map<String, Object?>> userNoteCalls = [];

  /// `children` / `u:<userId>` の順に積む。
  final List<String> order = [];

  final Map<String, List<ProbeNote>> childrenByNote = {};
  final Map<String, List<ProbeNote>> notesByUser = {};

  /// セットすると毎回これを投げる。
  Object? childrenFailWith;
  Object? userNotesFailWith;

  /// このユーザーだけ失敗させる。
  final Map<String, Object> userFailures = {};

  @override
  Future<List<ProbeNote>> children({
    required Uri base,
    required String token,
    required String noteId,
    required int sinceDate,
    required int untilDate,
    int limit = 10,
  }) async {
    order.add('children');
    childrenCalls.add({
      'base': base.toString(),
      'token': token,
      'noteId': noteId,
      'sinceDate': sinceDate,
      'untilDate': untilDate,
      'limit': limit,
    });
    final error = childrenFailWith;
    if (error != null) {
      throw error;
    }
    return childrenByNote[noteId] ?? const <ProbeNote>[];
  }

  @override
  Future<List<ProbeNote>> userNotes({
    required Uri base,
    required String token,
    required String userId,
    required int sinceDate,
    required int untilDate,
    int limit = 3,
  }) async {
    order.add('u:$userId');
    userNoteCalls.add({
      'base': base.toString(),
      'token': token,
      'userId': userId,
      'sinceDate': sinceDate,
      'untilDate': untilDate,
      'limit': limit,
    });
    final error = userFailures[userId] ?? userNotesFailWith;
    if (error != null) {
      throw error;
    }
    return notesByUser[userId] ?? const <ProbeNote>[];
  }
}

/// `notifications` の 1 行を置く。[myNoteId] はノート単位のまとめ先。
///
/// [type] が `reaction` なら `payload.note` は自分のノート、`reply` / `quote`
/// なら子ノートになる（design §2.2）。
Future<void> seedNotificationRow(
  AppDatabase db, {
  required String id,
  required String type,
  required String myNoteId,
  required int createdAt,
  String accountId = 'a1',
  String userId = 'u1',
  String? username,
  String? host,
  String? text,
  String? cw,
  String? reaction = '👍',
  int? notifiedAt,
}) async {
  final childNoteId = type == 'reaction' ? myNoteId : 'note-$id';
  await db
      .into(db.notifications)
      .insert(
        NotificationsCompanion.insert(
          id: id,
          accountId: accountId,
          notificationId: id,
          type: type,
          userId: Value(userId),
          noteId: Value(childNoteId),
          myNoteId: Value(myNoteId),
          reaction: Value(reaction),
          payloadJson: jsonEncode(
            notificationJson(
              id: id,
              type: type,
              userId: userId,
              username: username,
              host: host,
              noteId: childNoteId,
              replyId: type == 'reply' ? myNoteId : null,
              renoteId: type == 'quote' ? myNoteId : null,
              reaction: reaction,
              text: text,
              cw: cw,
              createdAt: createdAt,
            ),
          ),
          createdAt: createdAt,
          fetchedAt: createdAt,
          notifiedAt: Value(notifiedAt),
        ),
      );
}

/// 関係キャッシュの 1 行を直接置く。
Future<void> seedRelation(
  AppDatabase db, {
  required String accountId,
  required String userId,
  bool isFollowing = false,
  bool isFollowed = false,
  bool isBlocking = false,
  bool isBlocked = false,
  required int cachedAt,
}) async {
  await db
      .into(db.relations)
      .insert(
        RelationsCompanion.insert(
          accountId: accountId,
          userId: userId,
          isFollowing: Value(isFollowing),
          isFollowed: Value(isFollowed),
          isBlocking: Value(isBlocking),
          isBlocked: Value(isBlocked),
          cachedAt: cachedAt,
        ),
      );
}
