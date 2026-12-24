# Stow Stack Send

Wi-Fi が戻るまで下書きを溜め、戻ったらまとめて知らせる Misskey クライアント。

- Android only（iOS はスコープ外）
- Flutter
- タイムラインは持たない
- 下書きは端末のみ
- 通知はリアクション・返信・引用Renote をノート単位でまとめる

設計は [docs/design.md](docs/design.md) を参照。

## Install

F-Droid から入れる（Android のみ）。

<img src="docs/fdroid-qr.png" alt="F-Droid リポジトリ追加用の QR" width="220">

- リポジトリ: `https://nananek.github.io/stow-stack-send/fdroid/repo`
- 指紋 (SHA-256): `A3:7C:03:E3:47:F6:19:A4:2A:BC:EB:CF:F8:E5:7C:48:FF:F2:13:49:9B:8C:6F:41:AF:BA:6A:01:82:EC:B6:5D`
- 追加: F-Droid → 設定 → リポジトリ → ＋ → QR をスキャン

APK を直接入れる場合は [Releases](https://github.com/nananek/stow-stack-send/releases/latest)。
配布ページ: <https://nananek.github.io/stow-stack-send/>

## 開発

Flutter 3.50.2 / Dart 3.14.2 で動く。Android SDK（JDK 同梱）と Flutter SDK の場所は環境ごとに違うので、置き場所に合わせて次を通す。

```sh
export PATH="$HOME/flutter/bin:$PATH"
export ANDROID_HOME="$HOME/android-sdk"
export JAVA_HOME="$ANDROID_HOME/jdk"

flutter pub get
dart run build_runner build     # Drift の生成物を作り直す
flutter analyze
flutter test                    # ユニット・ウィジェットテスト
flutter build apk --debug
```

### 端末での確認（MiAuth・アカウント・下書き）

ホストでスタブ Misskey を立て、エミュレータ上の実アプリで通す。

```sh
python3 tool/stub_misskey.py --port 8000 &

$ANDROID_HOME/emulator/emulator -avd stow_test -port 5558 \
  -no-window -no-audio -gpu swiftshader_indirect -no-snapshot &

flutter test integration_test/app_test.dart -d emulator-5558
```

- AVD はリポジトリ内の `.avd/`（git 管理外）。`ANDROID_AVD_HOME=$PWD/.avd` で起動する。
- アプリはデバッグビルドのときだけ、ループバックと `10.0.2.2` への平文 http を許す。
  リリースビルドは https のみ。
- 実機ではインスタンスのホスト名を入れて「MiAuth で承認」→ ブラウザで承認する。

### 配布

GitHub Pages は Actions artifact から公開するため、`gh-pages` ブランチは不要。
Release workflow が署名済み APK を Release に添付し、続く F-Droid workflow が索引・配布ページを
組み立てて Pages にデプロイする。

```sh
git tag v0.1.1 && git push origin v0.1.1
```

- 署名鍵は GitHub Actions の secrets に置く（`APP_KEYSTORE_B64` / `APP_KEYSTORE_PASSWORD` /
  `APP_KEY_PASSWORD` / `FDROID_KEYSTORE_B64` / `FDROID_CONFIG_YML`）。commit しない。
- 手元で索引を作り直すときは `tool/fdroid-update.sh <apk>`（鍵は `~/.config/fdroid/` の控え）。
- Pages の Source は GitHub Actions。初回は `fdroid` workflow を `main` から手動実行し、
  `github-pages` Environment の許可対象に `main` とリリースタグ `v*` を含める。
- インデックス署名鍵の指紋は README と配布ページに書く。変えるときは両方直す。
- `versionCode` を上げないと F-Droid は更新を出さない（`pubspec.yaml` の `+N`）。

## License

MIT
