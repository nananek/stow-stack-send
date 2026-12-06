import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:stowstacksend/domain/network_gate.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';
import 'package:stowstacksend/infrastructure/misskey/note_api.dart';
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

/// `notes/create` のフェイク。
///
/// [failures] に積んだ順に失敗する。空なら成功して `note-<n>` を返す。
class FakeNoteApi implements NoteCreateApi {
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
    });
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

/// アカウント 1 件を、トークン付きで作る。
Future<void> seedAccount(
  AppDatabase db, {
  required String id,
  String host = 'misskey.example',
  String tokenRef = 'ref',
  String token = 'token',
  MemoryTokenStore? tokens,
  bool primary = true,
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
        ),
      );
  if (tokens != null) {
    await tokens.write(tokenRef, token);
  }
}
