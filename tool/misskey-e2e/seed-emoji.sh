#!/bin/sh
# E2E 用のカスタム絵文字を 1 つ入れる（`/api/emojis` に載る）。
#
#   tool/misskey-e2e/seed-emoji.sh            # stowblob を入れる
#   tool/misskey-e2e/seed-emoji.sh myemoji    # 名前を変える
#
# 画像は実際には用意しない。解決（名前 → URL）と描画の確認だけが目的なので、
# URL は 10.0.2.2（エミュレータからホスト）を指しておく。
set -eu

name=${1:-stowblob}
cd "$(dirname "$0")"

docker compose exec -T db psql -U misskey -d misskey -v ON_ERROR_STOP=1 -c \
  "insert into emoji(id,name,host,\"originalUrl\",\"publicUrl\",aliases,\"localOnly\",\"isSensitive\",\"roleIdsThatCanBeUsedThisEmojiAsReaction\")
   values ('e2e-$name','$name',null,
           'http://10.0.2.2:3000/emoji/$name.png',
           'http://10.0.2.2:3000/emoji/$name.png',
           '{}',false,false,'{}')
   on conflict do nothing;" >/dev/null
echo "seeded: $name"
