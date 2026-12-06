#!/usr/bin/env bash
# F-Droid リポジトリ（gh-pages の fdroid/repo）を APK から作り直す。
#
#   tool/fdroid-update.sh <apk> [versionCode]
#
# 前提:
#   - fdroid (fdroidserver) が PATH にある
#   - リポジトリ署名鍵 ~/.config/fdroid/stow-stack-send.p12 と、そのパスワードを
#     書いた ~/.config/fdroid/pass（0600）がある
#   - gh-pages ブランチに index.html と qr.png が既にある（このスクリプトは触らない）
#
# やること: 一時ディレクトリで索引を作り、gh-pages の fdroid/repo を置き換えて push する。
set -euo pipefail

APK=${1:?usage: tool/fdroid-update.sh <apk> [versionCode]}
REPO_URL="https://nananek.github.io/stow-stack-send/fdroid/repo"
KEYSTORE="$HOME/.config/fdroid/stow-stack-send.p12"
PASSFILE="$HOME/.config/fdroid/pass"
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BRANCH=gh-pages

[ -f "$APK" ] || { echo "APK がありません: $APK" >&2; exit 1; }
[ -f "$KEYSTORE" ] || { echo "keystore がありません: $KEYSTORE" >&2; exit 1; }
[ -f "$PASSFILE" ] || { echo "パスワードファイルがありません: $PASSFILE" >&2; exit 1; }
command -v fdroid >/dev/null || { echo "fdroid が見つかりません" >&2; exit 1; }

WORK=$(mktemp -d)
WT=""
cleanup() { [ -n "$WT" ] && git -C "$ROOT" worktree remove --force "$WT" 2>/dev/null || true; rm -rf "$WORK"; }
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

# gh-pages の fdroid/repo だけを差し替える
WT=$(mktemp -d "$ROOT/../.gh-pages.XXXXXX")
git -C "$ROOT" fetch origin "$BRANCH"
git -C "$ROOT" worktree add --detach "$WT" "origin/$BRANCH" >/dev/null
rm -rf "$WT/fdroid/repo"
mkdir -p "$WT/fdroid"
cp -a "$WORK/repo" "$WT/fdroid/repo"

git -C "$WT" add -A
if git -C "$WT" diff --cached --quiet; then
  echo "索引に変更はありません"
  exit 0
fi
git -C "$WT" commit -q -S -m "fdroid: update index"
git -C "$WT" push origin "HEAD:$BRANCH"
echo "更新しました: $REPO_URL"
