#!/usr/bin/env bash
# E2E 用の Misskey を起動し、最初の管理者を作ってトークンを環境に渡す。
#
#   bash tool/misskey-e2e/start.sh          # GITHUB_ENV があればそこへ、無ければ標準出力へ
set -euo pipefail

cd "$(dirname "$0")"
COMPOSE="docker compose -f docker-compose.yml"
LOG=$(mktemp)

$COMPOSE up -d >"$LOG" 2>&1 || { tail -30 "$LOG" >&2; exit 1; }

echo "waiting for the instance..."
for _ in $(seq 1 80); do
  if curl -fsS -m 3 -o /dev/null -X POST http://127.0.0.1:3000/api/meta \
      -H 'content-type: application/json' -d '{}'; then
    echo "up"
    break
  fi
  sleep 3
done

PW=$(openssl rand -hex 16)
TOKEN=$(curl -fsS -X POST http://127.0.0.1:3000/api/admin/accounts/create \
  -H 'content-type: application/json' \
  -d "{\"username\":\"e2e\",\"password\":\"$PW\"}" \
  | python3 -c 'import json,sys;print(json.load(sys.stdin)["token"])')

[ -n "$TOKEN" ] || { echo "admin token を取得できませんでした" >&2; exit 1; }

if [ -n "${GITHUB_ENV:-}" ]; then
  echo "MISSKEY_ADMIN_TOKEN=$TOKEN" >> "$GITHUB_ENV"
  echo "MISSKEY_HOST=http://127.0.0.1:3000" >> "$GITHUB_ENV"
  echo "token を GITHUB_ENV に渡しました"
else
  echo "MISSKEY_HOST=http://127.0.0.1:3000"
  echo "MISSKEY_ADMIN_TOKEN=$TOKEN"
fi
