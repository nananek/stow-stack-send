# Stow Stack Send

Wi-Fi が戻るまで下書きを溜め、戻ったらまとめて知らせる Misskey クライアント。

- Android only（iOS はスコープ外）
- Flutter
- タイムラインは持たない
- 下書きは端末のみ
- 通知はリアクション・返信・引用Renote をノート単位でまとめる

設計は [docs/design.md](docs/design.md) を参照。

配布ページ: <https://nananek.github.io/stow-stack-send/>（APK は Releases）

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

## License

MIT
