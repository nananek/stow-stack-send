#!/usr/bin/env bash
# ローカルで F-Droid リポジトリ index を APK から作る（Pages へは公開しない）。
#
#   tool/fdroid-update.sh <apk> [versionCode]
#
# 前提:
#   - fdroid (fdroidserver) が PATH にある
#   - リポジトリ署名鍵 ~/.config/fdroid/stow-stack-send.p12 と、そのパスワードを
#     書いた ~/.config/fdroid/pass（0600）がある
#
# やること: 一時ディレクトリで索引を作り、build/fdroid/repo に出力する。
set -euo pipefail

APK=${1:?usage: tool/fdroid-update.sh <apk> [versionCode]}
REPO_URL="https://nananek.github.io/stow-stack-send/fdroid/repo"
KEYSTORE="$HOME/.config/fdroid/stow-stack-send.p12"
PASSFILE="$HOME/.config/fdroid/pass"
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUTPUT="$ROOT/build/fdroid"

[ -f "$APK" ] || { echo "APK がありません: $APK" >&2; exit 1; }
[ -f "$KEYSTORE" ] || { echo "keystore がありません: $KEYSTORE" >&2; exit 1; }
[ -f "$PASSFILE" ] || { echo "パスワードファイルがありません: $PASSFILE" >&2; exit 1; }
command -v fdroid >/dev/null || { echo "fdroid が見つかりません" >&2; exit 1; }

WORK=$(mktemp -d)
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

mkdir -p "$WORK/repo" "$WORK/metadata"
cp "$ROOT"/fdroid/metadata/*.yml "$WORK/metadata/"
cp "$APK" "$WORK/repo/"
PW=$(cat "$PASSFILE")

cat > "$WORK/config.yml" <<EOF
repo_url: $REPO_URL
repo_name: nananek
repo_description: Stow Stack Send
archive_older: 0
keystore: $KEYSTORE
keystorepass: "$PW"
repo_keyalias: stowstacksend
keypass: "$PW"
EOF
chmod 600 "$WORK/config.yml"

( cd "$WORK" && fdroid update ) | tee "$WORK/fdroid.log"
grep -q "INFO: 終了" "$WORK/fdroid.log" || { echo "fdroid update が失敗しました" >&2; exit 1; }

mkdir -p "$OUTPUT"
rm -rf "$OUTPUT/repo"
cp -a "$WORK/repo" "$OUTPUT/repo"
echo "索引を生成しました: $OUTPUT/repo"
echo "Pages への公開は Release workflow から行ってください。"
