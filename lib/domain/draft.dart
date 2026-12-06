/// 下書きの公開範囲。値は `notes/create` にそのまま渡す。
enum DraftVisibility {
  public('public', '公開'),
  home('home', 'ホーム'),
  followers('followers', 'フォロワー');

  const DraftVisibility(this.wire, this.label);

  final String wire;
  final String label;

  static DraftVisibility fromWire(String? value) => values.firstWhere(
    (v) => v.wire == value,
    orElse: () => DraftVisibility.public,
  );
}

/// design §3.2 の状態。
///
/// [blocked] は design §3.5 の「認証エラーでアカウントのキューを止める」用。
/// 同じアカウントの他の下書きも送らずに待たせる。
enum DraftState {
  local('local', '未送信'),
  queued('queued', '送信待ち'),
  sending('sending', '送信中'),
  sent('sent', '送信済み'),
  failed('failed', '失敗'),
  blocked('blocked', '要再認証');

  const DraftState(this.wire, this.label);

  final String wire;
  final String label;

  static DraftState fromWire(String? value) =>
      values.firstWhere((v) => v.wire == value, orElse: () => DraftState.local);
}
