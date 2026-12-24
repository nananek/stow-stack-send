# AGENT.md

エージェント（Claude Code / Codex / Hermes など）がこのリポジトリで作業するときの前提。
仕様の正は [docs/design.md](docs/design.md)。ここには**作り方**だけを書く。

## これは何か

Wi-Fi が戻るまで下書きを端末に溜め、戻ったらまとめて送る Misskey クライアント（Android のみ、Flutter）。
タイムラインは持たない。下書きは端末のみ。通知はリアクション・返信・引用をノート単位でまとめる。

## 構成

```text
lib/
├─ domain/          値と規則（Draft, DraftVisibility, instance URI の正規化）
├─ application/     サービスと状態（AccountService, DraftService, HomeController）
├─ infrastructure/  DB (Drift) / Misskey API / secure storage
└─ presentation/    画面とテーマ（theme.dart が配色・余白の唯一の出どころ）
integration_test/   端末（エミュレータ）で実アプリを動かす確認
tool/               開発用のスタブ（stub_misskey.py）
```

- 状態管理は `ChangeNotifier` で足りる範囲に留める。フレームワークを先行して増やさない。
- Misskey API は自前の Dio ラッパーで叩く。`misskey_dart` の `ApiService` / `MisskeyServer` は
  `LogInterceptor` がトークンと本文を出すので、そのまま使わない。
- トークンは `flutter_secure_storage`。DB にはキー名（`tokenRef`）だけを持つ。
- Drift のスキーマを変えたら `schemaVersion` を上げ、`MigrationStrategy.onUpgrade` に移行を書く。
  `lib/**/*.g.dart` は commit する（build_runner を回さない環境でもビルドできるように）。

## コマンド

Flutter SDK の場所は環境ごとに違う。`flutter` が PATH に無ければ置き場所を足す。

```sh
export PATH="$HOME/flutter/bin:$PATH"
export ANDROID_HOME="$HOME/android-sdk"
export JAVA_HOME="$ANDROID_HOME/jdk"

flutter pub get
dart run build_runner build       # Drift の生成物を作り直す
flutter analyze                   # 0 issue を保つ
flutter test                      # ユニット・ウィジェット
flutter build apk --debug
```

端末での確認（ホストでスタブを立て、エミュレータ上の実アプリで通す）:

```sh
python3 tool/stub_misskey.py --port 8000 &

$ANDROID_HOME/emulator/emulator -avd stow_test -port 5558 \
  -no-window -no-audio -gpu swiftshader_indirect -no-snapshot &

flutter test integration_test/app_test.dart -d emulator-5558
```

- AVD はリポジトリ内の `.avd/`（git 管理外）。`ANDROID_AVD_HOME=$PWD/.avd` で起動する。
- integration_test は**終わると APK をアンインストールする**。直後の `pm path` が空でも異常ではない。
- アプリはデバッグビルドのときだけ、ループバックと `10.0.2.2` への平文 http を許す。
- ブラウザを開くフローをテストで踏むと Chrome が前面に出て `pump()` が返らなくなる。
  `authorizationLauncher` に no-op を渡す。

## UI

見た目は紙面系（白・ベージュの明るい面・1 色のアクセント・1px 罫線）。規約は
[.agent/skills/ui-design/SKILL.md](.agent/skills/ui-design/SKILL.md) が正。
色・影・角丸・文字サイズは `lib/presentation/theme.dart` のトークンと `ThemeData` だけを触り、
画面側で色を直書きしない。

## 配布（Pages と F-Droid）

Pages と F-Droid リポジトリは GitHub Actions artifact から公開する。`gh-pages` ブランチや別リポジトリは使わない。

```text
docs/pages/                 配布ページのソース
├─ index.html      配布ページ
└─ (Actions artifact に fdroid/repo/ を追加してデプロイ)
```

- GitHub Pages の source は GitHub Actions。`gh-pages` ブランチが無くても公開できる。
- 初回は Pages の Source を GitHub Actions にし、`fdroid` workflow を `main` から手動実行する。
  `github-pages` Environment の Deployment branches and tags は `main` と `v*` を許可する。
- F-Droid のメタデータは `fdroid/metadata/<packageId>.yml`。
- 版番号はしばらく `0.1.x` のまま。上げるときは `version: 0.1.N+K`（K は versionCode、前回+1）。
- 版を出すのは **tag を push するだけ**（`v0.1.2` など）。`release.yml` が署名済み APK を作って
  Release に添付し、`fdroid.yml` が索引と Pages artifact を作り `actions/deploy-pages` で公開する。
- 鍵は **GitHub Actions の secrets** が正: `APP_KEYSTORE_B64` / `APP_KEYSTORE_PASSWORD` /
  `APP_KEY_PASSWORD` / `FDROID_KEYSTORE_B64` / `FDROID_CONFIG_YML`。
  PR では復元しない（tag と release のときだけ）。
- ローカルの `~/.config/stow-stack-send/` と `~/.config/fdroid/` は手元ビルド用の控え。
  **commit しない。** 無くすと更新版を配れなくなるので、Actions の外にも必ず控えを残す。
- オフラインで索引を作り直したいときだけ `tool/fdroid-update.sh <apk>`。
- README と配布ページに載せる指紋は、鍵を変えたら両方直す。

### APK の署名鍵

- アプリ署名鍵は Actions secrets（`APP_KEYSTORE_B64` ほか）。手元では
  `~/.config/stow-stack-send/release.jks` と `keystore.properties`（0600）に置く。
  **どちらも commit しない。**
- `android/app/build.gradle.kts` はそのファイルがあれば release をそれで署名し、
  無ければ debug 署名にフォールバックする（CI の debug ビルドが通るように）。
- 署名証明書 (SHA-256): `DF:CC:4D:A9:DF:83:22:2D:59:79:58:7E:66:38:1B:58:F4:59:C2:1B:D3:3B:78:38:1D:5D:9D:91:58:5C:73:6B`

## テストの方針

- 入力が結果を変えることをテストで固定する（ドラフトの並び、アカウント切替、cascade 削除など）。
- 端末テストはスタブの返すユーザー名に依存させない（スタブは呼ばれるたびに別のユーザーを返す）。
  期待値は保存後の DB / controller から取る。
- ネットワークが要る経路は、ローカルのスタブに対してだけ確認する。実インスタンスは使わない。

## ブランチと PR

- **`main` へ直接 push しない。** 変更は必ずブランチ → PR → CI 緑 → merge の順。
  `main` にはブランチ保護が掛かっていて、`analyze-and-test` が通らないと merge できない。
- ブランチ名は `<type>/<topic>`（`feat/paper-theme`、`fix/miauth-timeout` など）。
- merge は **merge commit**（squash は使わない。リポジトリ設定で squash / rebase は無効）。
  PR のタイトルは `<type>: <要約>`。各コミットは意味のある単位にし、本文に判断の理由を残す。
- CI は `.github/workflows/ci.yml`。`analyze-and-test`（analyze → test → `*.g.dart` の差分チェック）、
  `e2e`（`tool/misskey-e2e` で実 Misskey を立て、`test/real_misskey_test.dart` を流す）、
  `build-apk`（debug APK）。3 つとも main の必須チェック。
  `build_runner` を回して差分が出たら、生成物を commit し忘れている。
- バージョン番号だけの PR（`pubspec.yaml` の `version:`）は CI を待たずに merge してよい。
  保護の必須チェックを一時的に外し、merge したら戻す。

## コミット

- 外に出すリポジトリなので **rga で署名する**（`git commit -S`、`%G?` が `U`/`G` を確認）。
  ただし GitHub 上の merge commit は GitHub 側の鍵で署名される（`E` で正常）。
- まとめて実装するときは、次の順で進める。**3 で必ずユーザーに署名を依頼し、待つ。**
  1. 実装してコミット（署名できなければ無署名でよい）
  2. PR を出して CI が緑になるまで待つ
  3. ユーザーに署名を依頼する（`git commit --amend -S`、YubiKey の承認が要る）
  4. 署名付きで force-push し、CI がもう一度緑になるまで待つ
  5. `gh pr merge --merge`
- **署名を依頼する前に merge しない。** CI が緑でも、3〜4 を飛ばしてはいけない。
- ユーザーが席を外していて署名できない時間帯だけ、無署名のまま merge して
  GitHub 側の署名に任せる（その判断を PR に書き残す）。
- メッセージは `<type>: <要約>`（feat / fix / test / docs / refactor）。本文に判断の理由を書く。
- マシン固有の値（ホスト名・tailnet 名・IP・絶対パス・uid）を書かない。文書でも
  「このホストの」のような言い回しを避け、`$HOME` かプレースホルダにする。

## 触らない

- `docs/design.md` の決定事項（スコープ・API スコープ・通知の方針）。変えるなら先に相談する。
- `.avd/`（検証用 AVD）と `build/`。どちらも git 管理外。
