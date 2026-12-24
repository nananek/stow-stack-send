# Stow Stack Send 設計書

- 状態: 設計レビュー反映版
- 更新日: 2026-12-06
- 対象: Android（Pixel 10a）
- ライセンス: MIT

## 0. 決定事項

| 項目 | 決定 |
| --- | --- |
| 表示名 | `Stow Stack Send` |
| applicationId | `work.chromoly.stowstacksend` |
| GitHub リポジトリ | `nananek/stow-stack-send` |
| ドメイン | `chromoly.work` |
| F-Droid リポジトリ | 同一リポジトリの GitHub Pages（Actions artifact 内 `fdroid/repo`） |
| ライセンス | MIT（`misskey_dart` も MIT） |
| 対象端末 | Pixel 10a（Android） |
| iOS | 永久にスコープ外 |
| タイムライン閲覧 | 永久にスコープ外 |
| 下書きの置き場所 | 端末のみ（Misskey の下書き API は使わない） |
| 認証 | MiAuth |
| アカウント | 複数（初期から） |
| 通知対象 | `reaction` / `reply` / `quote` のみ |
| 通知の集約 | 同じノートへの反応・返信・引用は 1 通にまとめ、更新する |
| リアクション表示 | 相互フォロー（`mutual`）のみ、既定 |
| 後追いプローブ | 既定オン。A・B 両方。成功後の再実行なし |
| プローブ初回 | クールタイム満了後、かつリアクション時刻から最短 15 分 |
| リアクション送信 | 変更・解除あり（削除→再追加）。5 回失敗で確定 |
| リアクション待ち | アプリ内バナーだけ（下書き通知には含めない） |
| チャンネル | 扱わない |
| 配信 | GitHub Pages 上の自家 F-Droid リポジトリ |
| 下書きエクスポート | zip（インポートも対応） |
| 最低 Misskey バージョン | 2025.7 以降を主対象 |

## 1. コンセプト

- モバイル回線で SNS を消費しない。通信は Wi-Fi に限定する。
- 下書きは端末に溜める。書いている間は 1 バイトも送らない。
- 写真は「送ると決めた時」だけアップロードする。
- 通知は「Wi-Fi が来た時」にまとめて出す。
- リアクションは、関係のある人からのものだけを表示する。
- 返信・引用Renote も、同じノートの反応として 1 通にまとめる。

## 2. 利用する Misskey API

要求スコープは 5 つ。

```text
read:account
write:notes
write:drive
read:notifications
write:reactions
```

`write:account` は使わない。下書きを端末に置くため。

| 用途 | エンドポイント | スコープ |
| --- | --- | --- |
| ログイン | MiAuth | — |
| 認証確認・自分の情報 | `i` | `read:account` |
| フォロー関係の一括判定 | `users/relation` | `read:account` |
| 通知取得 | `i/notifications` | `read:notifications` |
| 子ノート（返信・引用） | `notes/children` | 不要 |
| ユーザーのノート | `users/notes` | 不要 |
| 単一ノート取得 | `notes/show` | 不要 |
| 投稿・返信・引用 | `notes/create` | `write:notes` |
| 画像アップロード | `drive/files/create` | `write:drive` |
| リアクション送信 | `notes/reactions/create` | `write:reactions` |
| リアクション解除 | `notes/reactions/delete` | `write:reactions` |

`users/notes`、`notes/show`、`notes/children` は `read:account` を要求しない。要求する 5 スコープは上記のままでよいが、エンドポイントとの対応はこの表を正とする。

### 2.1 通知取得

`i/notifications` を次の条件で呼ぶ。

- `includeTypes: ["reaction", "reply", "quote"]`
- `markAsRead: false`（必須。他クライアントの未読を消さない）
- `limit: 30`
- `sinceDate` / `untilDate`（ミリ秒）
- 必要に応じて `untilId`

`sinceId` だけの差分取得は使わない。型で絞ると、対象の通知が 0 件の期間にカーソルを進められず、同じ範囲を走査し続けるため。

取得手順は次のとおり。

1. アカウント追加時に `lastNotificationFetchedAt = now` を保存する。過去の通知は遡らない。
2. ポーリング時に `untilDate = now`、`sinceDate = lastNotificationFetchedAt - 60 秒` とする。60 秒の重なりは時計ずれと取りこぼし対策。
3. `i/notifications` を呼び、返ってきた通知を `createdAt` の昇順で処理する。
4. `(accountId, notificationId)` の一意制約で重複を排除する。
5. 応答が `limit` 件なら、`untilId` に最も古い通知 ID を入れて繰り返す。応答が空になったら終了する。
6. 処理が終わったら `lastNotificationFetchedAt = untilDate` を保存する。途中で落ちても、60 秒の重なりと一意制約でリカバリできる。

`i/notifications` のレート制限は 30 回/30 秒。ページングが多くなる場合は間隔をあける。

### 2.2 通知の型と payload

`i/notifications` は型を指定しなければ多くの種類を返す。本アプリは次の 3 つだけを使う。

- `reaction`: 自分のノートへのリアクション。`note` はリアクションされた自分のノート、`user` はリアクター、`reaction` は絵文字。
- `reply`: 自分のノートへの返信。`note` は返信ノート。`note.replyId` が自分のノート ID。
- `quote`: 自分のノートの引用Renote。`note` は引用ノート。`note.renoteId` が自分のノート ID。

`reply` と `quote` は `note` に子ノートの本文・ファイル・引用元が入る。`myNoteId` は `replyId` / `renoteId` から取る。どちらも null の場合は、このアプリの対象外として捨てる。

その他の通知（`mention`、`follow`、`renote`、`pollEnded`、`app` など）は取得しない。取得対象を増やすと、ノート本文を含む重い payload が増えるため。

### 2.3 サーバー側で除外されるもの

通知のパック時に次は落ちる。クライアントで再実装しない。

- 自分がミュートしている相手
- ミュートしたインスタンスの相手
- サスペンドされたアカウント
- 削除済みユーザー / 削除済みノート
- 通知設定で無効にした種類

ブロックは別途、クライアント側の関係判定で除外する。

## 3. 下書き

### 3.1 端末のみ

サーバーの下書き API（`notes/drafts/*`）は使わない。

理由:

- 下書きを端末に置けば、その分の通信がゼロになる。
- 写真付き下書きをサーバーに置くと、下書き段階で Drive に上げる必要が出る。
- サーバー下書きの件数上限・レート制限を考えずに済む。
- `write:account` を要求せずに済む。

代償:

- 端末間の同期はしない。アプリ削除で下書きは消える。
- zip エクスポート / インポートを設定に置く。
- Android Auto Backup は無効にする。クラウドに下書きを送らないため。

### 3.2 状態

```text
local --(送信指示 & Wi-Fi)--> queued --> sending --> sent
  ^                              |          |
  |                              |          +--(失敗)--> failed --(再試行)--> queued
  +--(編集可)--------------------+          |
                                             +--(中断)--> queued（起動時に復旧）
```

- `local`: まだ送信指示していない。
- `queued`: 送信指示済み。Wi-Fi 待ち、または再試行待ち。
- `sending`: 送信中。
- `sent`: 送信成功。
- `failed`: 5 回失敗、または恒久エラー。

編集できるのは `local` / `queued` / `failed` のみ。`sending` 中はスナップショットを送る。

送信が確定した行は**端末に残さない**（行と、添えた画像の実体をその場で消す）。送ったものを手元に置いておく理由が無く、一覧と容量のノイズになるだけなので、確認は「タイムライン」（§11.4）で行う。

### 3.3 送信の前提

`INTERNET` を持ち、`TRANSPORT_WIFI` か `TRANSPORT_ETHERNET` のときだけ送る。モバイル回線しかない状態で送信を指示したら、送らずに `queued` にする。

`VALIDATED` / `NOT_METERED` は判定に使わない。F-Droid の `NetworkMonitor` と同じく、「オンライン」は `NET_CAPABILITY_INTERNET` だけで判断し、従量制は警告にとどめる。`VALIDATED` はポータル・VPN・到達性チェックが通らない網で false のままで、`NOT_METERED` は端末側で「従量制」に倒れている Wi-Fi で false になる。どちらも「Wi-Fi に居るのに送れない」状態を作る。

現在値は `activeNetwork` だけでなく、直近の `onCapabilitiesChanged` の capabilities も使う（`activeNetwork` が null を返す端末がある）。

### 3.4 送信順序

1. 未アップロードの画像を `drive/files/create` で送る。
2. 得た `fileId` を即座にローカルへ書き戻す（再アップロード防止）。
3. `notes/create` を呼ぶ。
   - `text`
   - `cw`
   - `visibility`
   - `visibleUserIds`（`specified` のとき）
   - `localOnly`
   - `fileIds`
   - `replyId`
   - `renoteId`
4. 成功で `sent`、`sentNoteId` を保存し、`lastPostedAt = now`。

`notes/create` は `createdNote` を返す。`misskey_dart` の `notes.create` は戻り値を捨てるため、このエンドポイントは自前ラッパーで呼ぶ。

### 3.5 再試行と重複

- 1 件ずつ、1 秒以上の間隔をあける。
- 失敗時は指数バックオフ。5 回失敗で `failed` にし、同期失敗通知を出す。
- 認証エラー（401/403）は `blocked` とし、アカウントのキューを止めて再認証を促す。
- ネットワークエラー / 5xx は `queued` に戻す。Wi-Fi が繋がったままでも `nextAttemptAt` で再試行する。
- 入力エラー（文字数超過、ファイル数超過、権限不足など）は再試行しない。
- `notes/create` には冪等キーがない。成功レスポンスを取りこぼした再送は重複投稿になりうる。MVP は at-least-once とし、UI に「ごく稀に重複する」と明記する。将来、送信前に `users/notes` で直近の同一本文を確認する。

### 3.6 予約投稿

`isActuallyScheduled` は使わない。Wi-Fi ゲートと直交するため。

## 4. 認証（MiAuth）

1. `session = UUID v4`
2. Custom Tabs で開く。

   ```text
   https://{host}/miauth/{session}
     ?name=Stow%20Stack%20Send
     &callback=work.chromoly.stowstacksend://miauth
     &permission=read:account,write:notes,write:drive,read:notifications,write:reactions
   ```

3. 承認後、次へ **POST** する。

   ```text
   /api/miauth/{session}/check
   ```

   `/api/miauth/{session}` ではない。現行の Misskey は `/check` 付き。

4. 応答 `{ ok: true, token, user }` から token を保存する。`user` は `UserDetailedNotMe` なので、必要なら `i` で自分の情報を取得する。
5. token / host / userId / username / displayName / avatarUrl を保存する。

- WebView は使わず、Custom Tabs（`flutter_web_auth_2` など）を使う。
- callback が返らない場合に備えてポーリングを併走させる。
- session は 1 回きり。失敗時に使い回さない。
- `misskey_dart` の `MisskeyServer.checkMiAuthToken` は正しい URL を持つ。ただし response body をログに出す設定があるため、初期化後に無効化する。

## 5. 複数アカウント

- `Misskey` クライアントは host と token に紐づく。アカウントごとに 1 インスタンス生成し、レジストリで保持する。
- クールタイム・通知カーソルはアカウント単位。
- 通知はノート単位。ノートは 1 アカウントに属するため、アカウントをまたぐ集約はしない。
- トークンは `flutter_secure_storage`（Keystore 裏）。DB にはキー名だけ持つ。
- アカウント削除時は、トークン、通知、関係キャッシュ、未送信リアクションを削除する。下書きは残すか削除するかを確認する。

## 6. 通知

### 6.1 集約単位

| 通知 | チャンネル | トリガ | 集約 |
| --- | --- | --- | --- |
| 下書きスタック | `stow`（低重要度・サイレント） | Wi-Fi 復帰 | 1 通、固定 ID、アカウント別セクション |
| ノートの反応 | `reactions`（表示名「リアクションと返信」） | Wi-Fi 復帰 / 15 分 Worker | ノート単位で 1 通、更新する |
| 同期失敗 | `stow` | 送信トランザクション終了時 | 1 通、タップで該当へ |

ノートの反応には `reaction` / `reply` / `quote` をまとめる。同じノートへの追加は同じ通知 ID を更新する。複数ノートの通知が同時に出る場合は、`groupKey` でまとめ、サマリー通知を 1 つ出す。

### 6.2 クールタイム

- `now - lastPostedAt < cooldown`（既定 15 分、アカウント別）の間は通知しない。
- ノートの反応通知は、`max(cooldownUntil, earliestEventAt + 15 分)` まで待つ。リアクションを含むノートは、`earliestReactionAt + 15 分` のプローブ完了も待つ。
- 満了時にノート単位で集約して 1 通。
- 通知後に同じノートへ追加の反応が来たら、次の Wi-Fi ポーリングで同じ通知を更新する。再度 15 分待たない。
- リアクション送信は `lastPostedAt` を更新しない。

### 6.3 表示ポリシー

`reaction` の表示にだけ適用する。`reply` / `quote` は自分宛ての直接的な反応なので、サーバー側のミュート・サスペンド・削除を除き、そのまま表示する。

| モード | 条件 |
| --- | --- |
| `mutual`（既定） | `isFollowing && isFollowed` |
| `following` | `isFollowing` |
| `followed` | `isFollowed` |
| `any` | `isFollowing || isFollowed` |
| `all` | 常に表示 |

- ブロック（`isBlocking` / `isBlocked`）はモードに関係なく常に除外する。
- `mutual` 既定の帰結として、一方的にフォローしてきた相手のリアクションは表示されない。
- 非表示にしても通知カーソルは進める。
- 非表示件数はノート単位で記録し、「他 N 件は非表示」と 1 行出す。全件非表示でも、通知自体は出す。黙って消すと「リアクションが来なくなった」と誤解されるため。
- `reply` / `quote` は `note` の著者で判定しない。通知の `user` は返信者・引用者本人。

### 6.4 フォロー関係の判定

`users/relation` を使う。

- `userId` は配列を受け付ける。単一指定でもレスポンスは常に配列。
- 1 人だけなら単数版、複数なら配列版。配列版はクエリ数が 8 で固定だが、自分のフォロー全件とフォロワー全件を取得するため、1 人では単数版の方が軽いことがある。
- リアクターは 50 件ずつ分割してバッチで渡す。
- 結果は `relations` に 24 時間キャッシュする。
- 相手側のフォロー解除は、キャッシュ TTL の分だけ反映が遅れる。
- 鍵アカウントでも公開ノートはフォロー外から見える。リアクションが見えないのはフォロワー限定ノートの話。

### 6.5 通知の本文

例:

```text
タイトル: 3 new interactions on your note
本文:
  @nana@misskey.io
  「今日の…」

  ↩ @bob: "返信の本文…"
  ❝ @carol: "引用の本文…"
  ♥ @alice (mutual)
    → "あの話おもしろかった" (12 min later)
  ♥ @dave (mutual)
    ・no follow-up found
  ─ 3 reactions from others hidden
```

- 返信・引用を先に、リアクションを後に並べる。
- 返信・引用は最大 3 件、リアクションは最大 3 件。超過分は「and N more」。
- CW 付きノートは、ロック画面では本文を出さず CW だけ出す。`flutter_local_notifications` 23 には
  publicVersion 相当が無いため、CW 付きは通知の本文自体を CW だけにして出す。
- ノートが削除されたら通知を取り消す。
- 通知をタップしたら、そのノートの詳細（対象ノート＋自分のノート）を開く。アカウントはノートから確定するため、アカウント選択は挟まない。

## 7. 後追いプローブ

リアクションだけして、メンションもなしに別ノートで感想を書くケースを拾う。返信・引用は通知自体に入るため、プローブはリアクション起点のみ。

### 7.1 実行条件

- Wi-Fi 時のみ。
- クールタイム満了後、かつ最初のリアクション時刻から 15 分後。
- 成功したら再実行しない。`note_probe_state.probedAt` を立てる。
- 通信エラー / 5xx のときは `probedAt` を立てず、次の Wi-Fi で再試行する。成功後の再実行はしない。
- 新しいリアクションが後から来ても再プローブしない。通知には既存の follow-up キャッシュだけを使う。

### 7.2 窓

```text
sinceDate = 最初のリアクション時刻
untilDate = min(now, 最初のリアクション時刻 + 24h)
```

初回プローブは 15 分後なので、通常は `untilDate = now`。24 時間は、オフラインが長引いた場合の上限。

### 7.3 プローブ B: `notes/children`

```text
POST notes/children
{ "noteId": "<リアクションされた自分のノート>", "sinceDate": <窓開始>, "untilDate": <窓終了>, "limit": 10 }
```

- 返信と本文付きの引用Renote を返す。純粋なRenote は除外される。
- `requireCredential: false`。可視性フィルタは `me` があれば効く。
- `sinceDate` / `untilDate` / `sinceId` / `untilId` が使える。`limit` は 1–100、既定 10。
- `misskey_dart` の `NotesChildrenRequest` は日付パラメータを持たないため、自前ラッパーで呼ぶ。

### 7.4 プローブ A: `users/notes`

```text
POST users/notes
{ "userId": "<リアクター>", "sinceDate": <窓開始>, "untilDate": <窓終了>,
  "withRenotes": true, "withReplies": false, "withChannelNotes": false,
  "allowPartial": true, "limit": 3 }
```

- `withReplies` と `withFiles` は同時指定不可（`BOTH_WITH_REPLIES_AND_WITH_FILES`）。`withReplies: false` なので、`withFiles` は不要。`withFiles` を指定しなければファイル付きもテキストのみも返る。
- チャンネルノートは `withChannelNotes: false` で除外。
- ブロックされていると空配列が返る。エラーではないので「反応なし」と区別できない。
- `followers` 可視性はフォローしていないと落ち、`specified` は宛先でないと落ちる。
- `allowPartial` は `true`。
- ミュート処理は要求者自身のミュートを無視するため、ミュート済みの相手のノートも返る。クライアント側で落とす。
- 窓は必ず両側を閉じる。片側だけだと無関係な直近ノートが混ざる。

### 7.5 統合

1. `note_events` から `kind = reaction` のイベントを `myNoteId` ごとにまとめる。
2. 表示ポリシーで対象リアクターを絞る。
3. B: `notes/children(myNoteId, sinceDate=窓開始, untilDate=窓終了, limit=10)`。
4. B の子ノートの著者をリアクター ID と照合する。著者がリアクターでない子ノートは捨てる。
5. B で反応が見つからなかったリアクターだけ A: `users/notes` を呼ぶ。
6. 統合・重複排除（`noteId` キー）。
7. フィルタ:
   - 自分のノートは除外
   - 純粋Renote は除外
   - ミュート済みユーザーは除外
   - `seen_notes` にある noteId は除外
8. スコアリングして、ノートごとに上位 3 件を通知に載せる。

B は自分のノート単位なので、リアクターが何人いても 1 リクエスト。B を先に打つ。A は B で反応が見つからなかったリアクター 1 人につき 1 回、`limit: 3`。

### 7.6 スコア

- 引用Renote（B）: +100
- 返信（B）: +80
- 自分へのメンション、または自分のノート URL を含む: +60
- 同じスレッド: +40
- リアクション時刻からの経過: `max(0, 24 - 時間) * 2`
- 同点は `createdAt` の新しい順。

「関連ノートが見つからなかった」ことも通知に書く。探したのに無いのか、探していないのかを分けるため。

### 7.7 コスト

| 項目 | 回数 |
| --- | --- |
| プローブ B | リアクションされた自分のノート 1 件につき 1 回 |
| プローブ A | B で反応がなかったリアクター 1 人につき 1 回（上限 3 件） |
| 実行条件 | Wi-Fi 時のみ、クールタイム経過後 |
| 再実行 | 成功後はしない。失敗時のみ次回 Wi-Fi |

鍵アカウントでフォロー外の相手、および連合遅延は対象外。ベストエフォートであることを UI に明記する。後追い探索は初回のみで、その後の関連ノートは拾わない。

## 8. 返信・リアクション送信

### 8.1 返信

通知から辿ったノートに対して返信する。返信は通常の下書きと同じローカルの下書きとして積む。

- `replyId` に対象ノート ID を入れる。
- 送信は下書きキューに乗る。
- Wi-Fi があれば送信、なければ `queued`。

### 8.2 リアクション

リアクションも送信キューに乗せる。下書きとは別テーブルにし、Wi-Fi ゲートと `SyncOrchestrator` だけ共有する。

#### テーブル

```sql
pending_reactions (
  id              TEXT PRIMARY KEY,
  accountId       TEXT NOT NULL,
  noteId          TEXT NOT NULL,
  reaction        TEXT,
  operation       TEXT NOT NULL DEFAULT 'add', -- add | replace | remove
  state           TEXT NOT NULL,               -- queued | sending | sent | failed | blocked | canceled
  createdAt       INTEGER NOT NULL,
  updatedAt       INTEGER NOT NULL,
  attemptCount    INTEGER NOT NULL DEFAULT 0,
  nextAttemptAt   INTEGER,
  lastErrorCode   TEXT,
  lastErrorMessage TEXT,
  sentAt          INTEGER
);

CREATE UNIQUE INDEX pending_reactions_note
  ON pending_reactions(accountId, noteId)
  WHERE state != 'canceled';
```

Misskey は 1 ユーザー 1 ノートにつき 1 リアクション。`(accountId, noteId)` を一意にする。

#### 状態

```text
queued --(Wi-Fi gate & nextAttemptAt <= now)--> sending
sending --(success / ALREADY_REACTED)--> sent
sending --(network / 5xx / 429)--> queued   (attempt++, backoff)
sending --(401 / 403)--> blocked
sending --(恒久エラー)--> failed
sending --(アプリ kill)--> queued           (起動時に復旧)
queued --(ユーザーが取り消し)--> canceled
failed --(ユーザーが再試行)--> queued
blocked --(再認証)--> queued
```

`ALREADY_REACTED` を成功として扱う。これにより、`sending` 中にアプリが落ちても、起動時に古い `sending` を `queued` に戻して安全に再送できる。

#### 変更・解除

- `add`: `notes/reactions/create`
- `replace`: `notes/reactions/delete`（`NOT_REACTED` は無視）→ `notes/reactions/create`
- `remove`: `notes/reactions/delete`（`NOT_REACTED` は成功扱い）

`notes/reactions/delete` は 60 回/時、最小間隔 3 秒。`replace` は delete 成功後に create が失敗しても `failed` にせず、`replace` のまま再試行する。

#### エラー

| 条件 | 状態 | 動き |
| --- | --- | --- |
| 成功 / `ALREADY_REACTED` | `sent` | 完了 |
| `NOT_REACTED`（delete） | `sent` | 既に解除済み |
| `NO_SUCH_NOTE` | `failed` | 再試行しない |
| `CANNOT_REACT_TO_RENOTE` | `failed` | 再試行しない |
| `YOU_HAVE_BEEN_BLOCKED` | `failed` | 再試行しない |
| 401 / 403 | `blocked` | アカウントのキューを止め、再認証 |
| 429 | `queued` | `Retry-After`、なければバックオフ |
| ネットワーク / 5xx | `queued` | バックオフ |
| アプリ kill | `queued` | 起動時に復旧 |
| ユーザー取り消し | `canceled` | 送信前なら削除 |

バックオフは `5 秒 → 15 秒 → 1 分 → 5 分 → 15 分`、5 回失敗で `failed`。ジッターを入れ、`failed` になったら同期失敗通知を出す。ユーザーが手動で再試行できる。

#### 順序と表示

- 下書きを先、リアクションを後に処理する。
- リアクションは 1 件ずつ、1 秒以上の間隔。
- 成功は通知しない。
- 待ち件数はアプリ内バナーに「下書き N 件・リアクション M 件」と出す。下書きスタック通知には含めない。
- 恒久失敗は `stow` チャンネルの同期失敗通知に出す。
- ノート詳細に「Wi-Fi 待ち」「送信中」「送信済み」「失敗」を表示する。

### 8.3 送信キューと通知の関係

- リアクション送信は `lastPostedAt` を更新しない。
- リアクションの成功で通知カーソルは進めない。
- 返信は `notes/create` なので、成功時に `lastPostedAt` を更新する。

## 9. データモデル

### 9.1 accounts

```text
id, host, userId, username, displayName?, avatarUrl?, tokenRef, addedAt, isPrimary
```

### 9.2 drafts

```text
id, accountId, text, cw?, visibility, visibleUserIdsJson?, localOnly,
replyId?, renoteId?, localTag?,
mediaJson, state, lastErrorCode?, lastErrorMessage?,
attemptCount, nextAttemptAt?,
sentNoteId?, createdAt, updatedAt, queuedAt?, sendingStartedAt?, sentAt?
```

`mediaJson`: `[{ localPath, mime, driveFileId?, isSensitive?, alt? }]`

`hashtag` は使わない。`notes/create` に `hashtag` パラメータはなく、ハッシュタグは本文から抽出される。ローカル分類が必要なら `localTag` とする。

`specified` を選べるようにするなら `visibleUserIdsJson` を必須にする。

### 9.3 accounts（通知とクールタイムの状態）

`accounts` に持つ（`accounts_state` は作らない。行数が同じで、JOIN が増えるだけのため）。

```text
lastNotificationFetchedAt?, lastPostedAt?, cooldownUntil?
```

`cooldownUntil` は `lastPostedAt + cooldown` のキャッシュ。なくてもよい。

### 9.4 notifications

```text
id, accountId, notificationId, type,        -- reaction | reply | quote
userId?, noteId?, myNoteId?, reaction?,
payloadJson, createdAt, fetchedAt, notifiedAt?
UNIQUE(accountId, notificationId)
INDEX (accountId, myNoteId, createdAt)
```

- `myNoteId`: reaction は `note.id`、reply は `note.replyId`、quote は `note.renoteId`。取れない通知は保存しない。
- `payloadJson`: `i/notifications` の 1 件をそのまま。本文・CW はここから読む。
- `notifiedAt`: 通知を出した時刻（未通知は null）。再起動しても二重に出さない。
- 表示ポリシー（`visible`）と非表示理由は列に持たず、提示のたびに `relations` とポリシーから決める（キャッシュの TTL で結果が変わるため）。

### 9.5 note_probe_state

```text
accountId, myNoteId, probedAt
PRIMARY KEY (accountId, myNoteId)
```

成功したプローブだけ `probedAt` を立てる。

### 9.6 relations

```text
accountId, userId, isFollowing, isFollowed, isBlocking, isBlocked, cachedAt
PRIMARY KEY (accountId, userId)
```

TTL 24 時間。`isMuted` は `users/relation` の応答に含まれないため持たない
（ミュートはサーバーが通知のパック時に落とす。§2.3）。

### 9.7 note_cache

```text
noteId, accountId, payloadJson, fetchedAt
PRIMARY KEY (noteId)
```

自分のノート、返信、引用、後追いノートの表示用キャッシュ。元の `follow_up_notes` を一般化したもの。

### 9.8 seen_notes

```text
accountId, noteId, firstSeenAt
PRIMARY KEY (accountId, noteId)
```

プローブ A/B の重複排除。

### 9.9 note_notifications

```text
accountId, myNoteId, androidId, lastNotifiedAt, hiddenReactionCount
PRIMARY KEY (accountId, myNoteId)
```

Android の通知 ID は 32bit。ハッシュだけに頼らず、この表で安定した ID を払い出す。

### 9.10 pending_reactions

8.2 のとおり。

## 10. 通信量の抑制

| 項目 | 方針 |
| --- | --- |
| 下書きの同期 | なし（端末のみ） |
| 写真アップロード | 送信確定時のみ。書きかけでは送らない |
| タイムライン | 取得しない |
| 通知 | Wi-Fi 時のみ。`reaction` / `reply` / `quote` のみ。時間カーソル + 30 件 |
| 単一ノート取得 | 通知タップ時のみ |
| WebSocket | 張らない |
| 画像表示 | アバターは Wi-Fi 時のみ。非 Wi-Fi 時はプレースホルダ |
| フォロー関係 | バッチ取得 + 24 時間キャッシュ |
| 後追いプローブ | ノート単位で B 1 回、A は必要なリアクターのみ |

## 11. 技術構成

```text
Flutter (Android only)
├─ presentation/      画面・通知 UI
├─ application/       SyncOrchestrator, CooldownService,
│                     ReactionVisibilityPolicy, FollowUpProbeService
├─ domain/            Draft, NoteEvent, PendingReaction, NetworkGate
├─ infrastructure/
│   ├─ misskey/       MisskeyGateway（misskey_dart + 自前ラッパー）
│   ├─ db/            Drift (SQLite)
│   ├─ network/       Wi-Fi 判定
│   └─ notify/        flutter_local_notifications
└─ platform/          MethodChannel（NetworkCapabilities 詳細判定）
```

```yaml
dependencies:
  misskey_dart:
    git:
      url: https://github.com/shiosyakeyakini-info/misskey_dart.git
      ref: 4455e7fbf15964d914a96ba5a634fd4078954681
```

### 11.1 `misskey_dart` の扱い

現行の `misskey_dart` には次の不足がある。

- `users.relation` がない。
- `notes/children` に `sinceDate` / `untilDate` がない。
- `INotificationsRequest` に `sinceDate` / `untilDate` がない。
- `notes.create` が `createdNote` を返さない。
- `ApiService` / `MisskeyServer` が `LogInterceptor` で token と本文をログに出す。

対策:

- `MisskeyGateway` を定義し、足りないエンドポイントは Dio で直接叩く。
- `users.relation`、`notes/children`、`i/notifications`（日付付き）、`notes/create`（戻り値あり）を自前実装する。
- `misskey_dart` の `ApiService` と `MisskeyServer` のインターセプタを初期化後に外す。ログは release で無効。
- commit を固定する。

主要 API は `i.notifications`、`drive.files.createAsBinary`、`notes.reactions.create`、`notes.reactions.delete`。`users.relation` と日付付き `notes/children` は自前。

### 11.2 Wi-Fi 復帰の検知

```text
ConnectivityManager.registerDefaultNetworkCallback
  → INTERNET && (TRANSPORT_WIFI || TRANSPORT_ETHERNET)
  が揃った瞬間に復帰イベントを 1 回だけ発火（デバウンス 5 秒）
```

- `VALIDATED` / `NOT_METERED` を見ない理由は §3.3。ポータル・VPN・従量制フラグで「Wi-Fi 待ち」のまま止まるのを避ける。
- 背景の通知取得（WorkManager）は `UNMETERED` のまま。従量制フラグの Wi-Fi では背景取得が走らないが、アプリを開けば取得する。
- アプリ起動時に現在のネットワークを確認する。
- アプリが kill されている場合に備え、WorkManager（最短 15 分、制約 `UNMETERED`）を併用する。実行時に Wi-Fi 条件を再確認する。
- Doze で復帰が遅れるのは仕様。「下書き N 件・リアクション M 件」をバナーで常設する。
- VPN 経由では `TRANSPORT_WIFI` が付かないことがある。MVP は VPN 非対応とし、設定で明示する。将来、下地ネットワークを見て許可する。
- Android 13 以降の `POST_NOTIFICATIONS` を要求する。
- `android:allowBackup="false"`。DB、画像、secure storage をクラウドバックアップに載せない。

### 11.3 画像

- 送信確定時にだけアップロードする。
- 送信前に圧縮する。既定は長辺 2048px、品質 85%。設定で変更できるようにする。
- `isSensitive` と alt text を下書きに持たせる。
- 最大 16 枚。1 枚失敗時はそのファイルだけ `driveFileId` を書かずに再試行し、成功済みは再アップロードしない。
- 添えた画像のサムネイルは**切り抜かずに全体**を出す（`BoxFit.contain`）。タップで拡大表示し、× / 背景タップ / 戻るのどれでも閉じられる。

### 11.4 タイムライン

- 送ったものを端末に残さない代わりに、自分のノートはサーバーから読む（`users/notes`）。
- `withFiles` は付けない。付けると**ファイル付きのノートだけ**に絞られる（テキストだけのノートが消える）。
- 上から新しい順、下まで辿ると `untilId` で続きを取る。引っぱって更新。
- 本文は MFM で描き、`:name:` と `:name@host:` は画像にする（§11.2 と同じ解決）。
- 添付画像はサムネイル（全体）で出し、タップで拡大。拡大は黒地に画像だけ（枠なし）、× は画面の右上に固定。

## 12. 配信

### 12.1 構成

```text
stow-stack-send/            # アプリ本体。配布物もこのリポジトリの中で完結させる
├─ docs/
│   ├─ design.md
│   └─ fdroid-qr.png        # README に置く追加用 QR
├─ fdroid/
│   └─ metadata/
│       └─ work.chromoly.stowstacksend.yml
├─ .github/workflows/
│   ├─ ci.yml              # analyze / test / 実 Misskey 相手の E2E / APK ビルド
│   ├─ release.yml         # tag v* → 署名済み APK を Release に添付
│   └─ fdroid.yml          # Release 完了 → 索引を作り Pages Actions でデプロイ
└─ docs/pages/index.html   # Pages 配布ページのソース
```

- 別リポジトリ（`fdroid-repo` など）や `gh-pages` ブランチは使わない。Pages の配信元は GitHub Actions。
- 初回は Pages の Source を GitHub Actions にして、`fdroid` workflow を `main` から手動実行する。
  `github-pages` Environment は `main` と `v*` を許可する。
- メタデータは `fdroid/metadata/<package.id>.yml`。`fdroid update` はカレントの
  `config.yml` を読むので、CI では作業ディレクトリに鍵と一緒に置いてから実行する。
- 署名鍵は **Actions の secrets**（`APP_KEYSTORE_B64` / `APP_KEYSTORE_PASSWORD` /
  `APP_KEY_PASSWORD` / `FDROID_KEYSTORE_B64` / `FDROID_CONFIG_YML`）。リポジトリに置かない。
  手元の `~/.config/...` はローカルビルド用の控えで、Actions の外にもバックアップする。

```yaml
repo_url: https://nananek.github.io/stow-stack-send/fdroid/repo
archive_older: 0
```

- GitHub Pages のプロジェクトサイトとして配信する。DNS 設定は不要。
- 将来 `f-droid.chromoly.work` に移す場合は、CNAME と `repo_url` の 1 行を変える。
- `versionName` と `versionCode` の両方を更新する。F-Droid の更新判定は versionCode。
- APK は GitHub Releases の署名済み APK をそのまま使う。CI で再ビルドしない（tag で作ったものを
  そのまま索引に入れる）。

### 12.2 README

```markdown
## Install (F-Droid)

[<img src="docs/qr.png" width="180" alt="F-Droid repository QR">](fdroidrepos://nananek.github.io/fdroid-repo/fdroid/repo?fingerprint=XXXX)

Scan with F-Droid, or add manually:

- Repository: `https://nananek.github.io/fdroid-repo/fdroid/repo`
- Fingerprint (SHA-256): `XX XX XX ...`
```

- QR はアプリ repo の `docs/qr.png` に置く。
- QR の内容は `https://nananek.github.io/fdroid-repo/fdroid/repo?fingerprint=...`。
- `fdroidrepos://` リンクも併記する。
- フィンガープリントは `fdroid update` の `Creating signed index with this key (SHA256):` の次行から取る。

### 12.3 CI

- `ci.yml`: `flutter analyze` / `flutter test` / 生成物の差分 / 実 Misskey を立てての E2E /
  debug APK のビルド。E2E は `tool/misskey-e2e/` の compose でインスタンスを立て、
  `test/real_misskey_test.dart` を流す（MiAuth・`i`・`notes/create`）。
- `release.yml`（tag `v*`）: secrets のアプリ署名鍵で APK を作り、Release に添付する。
- `fdroid.yml`（release 完了 / 手動）: secrets の索引鍵で `fdroid update` し、配布ページと
  F-Droid repo を Pages artifact としてデプロイする。`release: published` は GITHUB_TOKEN で
  作った Release では発火しないので `workflow_run` で受ける。
- アプリ署名鍵とリポジトリ署名鍵は別 secret。両方バックアップする。
- `versionCode` が前回より増えていることを確認する（tag を打つ前に pubspec の `+N` を上げる）。

## 13. マイルストーン

| # | 内容 | 完了条件 |
| --- | --- | --- |
| M0 | 雛形、`misskey_dart` 固定、MiAuth、アカウント一覧 | 自分のインスタンスで `i` が返り、2 つ目のアカウントも追加できる |
| M1 | ローカル下書き CRUD（Drift）、テキストのみ、アカウント切替 | 機内モードで書いて残る |
| M2 | Wi-Fi 判定、送信キュー、`notes/create` | 機内モード→Wi-Fi で実際に投稿される |
| M3 | 下書きスタック通知（複数アカウント集約） | 復帰時に 1 通だけ、アカウント別セクションで出る |
| M4 | 写真添付（送信時のみ Drive アップ、`driveFileId` の書き戻し） | 写真付き下書きが Wi-Fi 時だけ送出される |
| M5 | 通知取得（reaction/reply/quote）、時間カーソル、ノート単位集約、クールタイム、`users/relation` バッチ、`mutual` フィルタ | 投稿直後は鳴らず、相互フォロー以外のリアクションは非表示になる |
| M6 | 後追いプローブ A・B（初回のみ） | リアクション後に書かれた関連ノートが通知に載る |
| M7 | 返信・リアクション送信、リアクション変更・解除 | 通知から返信を書いて Wi-Fi で送れる。リアクションを付け替えられる |
| M8 | zip エクスポート/インポート、署名、Release、fdroid-repo、QR | Pixel 10a で F-Droid から更新できる |

## 14. 既知の制約

1. 写真付き下書きの送信は Wi-Fi 必須。
2. 端末間で下書きは同期されない。削除で消える。zip エクスポートで緩和。
3. 後追いプローブは初回のみ。鍵アカウントのフォロー外、連合遅延は対象外。
4. `mutual` 既定により、一方的フォロワーのリアクションは表示されない。
5. Doze により Wi-Fi 復帰の検知が最大十数分遅れることがある。
6. F-Droid の更新判定は versionCode。CI で `+N` の更新を忘れると更新が出ない。
7. `notes/create` に冪等キーがないため、成功レスポンスを取りこぼした再送は重複投稿になりうる。
8. 対象は Misskey 2025.7 以降。それ以前は日付パラメータがなく、通知取得が成立しない。
9. VPN 経由の Wi-Fi は MVP では検知対象外。
10. Android Auto Backup は無効。端末外に下書きを出さない。

## 15. 未決

1. 下書き編集画面の入力補完・MFM プレビューの範囲。
2. `drive/files` の孤立アップロード（投稿失敗で残ったファイル）の掃除。
3. アカウントごとの通知 ON/OFF を細かく持つか。
4. リアクションピッカーでカスタム絵文字を扱うか。
5. ロック画面に通知本文を出すか、CW のみにするか。
6. zip インポートのマージ規則（置換 / 追加 / 重複時の扱い）。
