#!/usr/bin/env python3
"""MiAuth の `check` と `i` だけを返す、開発・検証用のスタブ Misskey。

Android エミュレータからは `http://10.0.2.2:<port>` で届く。
アプリはデバッグビルドのときだけ、ループバックへの平文 http を許す。

    python3 tool/stub_misskey.py --port 8000

`check` は 1 回目から承認済み (ok: true) を返す。呼ばれるたびに別のユーザーを
返すので、「2 つ目のアカウントを追加できる」ことを手で確かめられる。
"""

import argparse
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

USERS = [
    {"id": "stub-user-1", "username": "nana", "name": "なな"},
    {"id": "stub-user-2", "username": "kaze", "name": "かぜ"},
]


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def _json(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length) if length else b"{}"
        try:
            request = json.loads(raw or b"{}")
        except json.JSONDecodeError:
            request = {}

        path = self.path.split("?")[0]

        if path.startswith("/api/miauth/") and path.endswith("/check"):
            index = self.server.check_count % len(USERS)
            self.server.check_count += 1
            user = USERS[index]
            self._json(
                200,
                {
                    "ok": True,
                    "token": f"stub-token-{index + 1}",
                    "user": user,
                },
            )
            return

        if path == "/api/i":
            token = request.get("i", "")
            index = 0
            if token.startswith("stub-token-"):
                index = max(0, int(token.removeprefix("stub-token-")) - 1) % len(USERS)
            user = dict(USERS[index])
            user["avatarUrl"] = "https://example.com/avatar.png"
            self._json(200, user)
            return

        if path == "/api/notes/create":
            # 受け取った内容をそのまま createdNote にして返す。ID は呼ばれる
            # たびに変える（アプリは sentNoteId に入った値だけを見る）。
            self.server.note_count += 1
            note_id = f"stub-note-{self.server.note_count}"
            text = request.get("text", "")
            if not isinstance(text, str) or not text.strip():
                self._json(
                    400,
                    {
                        "error": {
                            "code": "NO_TEXT",
                            "message": "text is required",
                        }
                    },
                )
                return
            self._json(
                200,
                {
                    "createdNote": {
                        "id": note_id,
                        "text": text,
                        "cw": request.get("cw"),
                        "visibility": request.get("visibility", "public"),
                        "localOnly": request.get("localOnly", False),
                        "replyId": request.get("replyId"),
                        "renoteId": request.get("renoteId"),
                    }
                },
            )
            return

        self._json(404, {"error": {"code": "NO_SUCH_ENDPOINT", "message": path}})

    def log_message(self, format, *args):
        print(f"{self.address_string()} {format % args}", flush=True)


class StubServer(ThreadingHTTPServer):
    check_count = 0
    note_count = 0


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()

    server = StubServer(("0.0.0.0", args.port), Handler)
    print(f"stub misskey on http://0.0.0.0:{args.port}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
