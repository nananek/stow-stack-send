#!/usr/bin/env python3
"""MiAuth・`i`・`notes/create`・`drive/files/create` を返す、検証用のスタブ。

Android エミュレータからは `http://10.0.2.2:<port>` で届く。
アプリはデバッグビルドのときだけ、ループバックへの平文 http を許す。

    python3 tool/stub_misskey.py --port 8000

`check` は 1 回目から承認済み (ok: true) を返す。呼ばれるたびに別のユーザーを
返すので、「2 つ目のアカウントを追加できる」ことを手で確かめられる。
"""

import argparse
import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

def _form_value(body: str, name: str) -> str:
    """multipart/form-data から 1 つのフィールドを素朴に取り出す。"""
    marker = f'name="{name}"'
    at = body.find(marker)
    if at < 0:
        return ""
    start = body.find("\r\n\r\n", at)
    if start < 0:
        return ""
    start += 4
    end = body.find("\r\n", start)
    return body[start:] if end < 0 else body[start:end]


USERS = [
    {"id": "stub-user-1", "username": "nana", "name": "なな"},
    {"id": "stub-user-2", "username": "kaze", "name": "かぜ"},
]


EMOJI_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "stub_emoji")

# スタブが持っている絵文字（ファイル名 = 絵文字名 + 拡張子）。
_EMOJI_FILES = ("emogif.gif", "emowebp.webp", "emoapng.png")


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_GET(self):
        path = self.path.split("?")[0]
        if path.startswith("/emoji/"):
            name = os.path.basename(path)
            full = os.path.join(EMOJI_DIR, name)
            if os.path.isfile(full):
                with open(full, "rb") as handle:
                    body = handle.read()
                self.send_response(200)
                self.send_header("Content-Type", "image/png")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
                return
        self._json(404, {"error": {"code": "NO_SUCH_ENDPOINT", "message": path}})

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
        # multipart（写真のアップロード）は JSON として読めない。型で分ける。
        content_type = self.headers.get("Content-Type", "")
        request = {}
        if "application/json" in content_type:
            try:
                request = json.loads(raw or b"{}")
            except (json.JSONDecodeError, UnicodeDecodeError):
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

        if path == "/api/emojis":
            host = self.headers.get("Host", "10.0.2.2:8000")
            self._json(
                200,
                {
                    "emojis": [
                        {
                            "name": name.split(".")[0],
                            "url": f"http://{host}/emoji/{name}",
                        }
                        for name in _EMOJI_FILES
                    ]
                },
            )
            return

        if path == "/api/users/notes":
            self._json(
                200,
                [
                    {
                        "id": "tl-note-2",
                        "text": "ふたつめのノート :emogif:",
                        "cw": None,
                        "createdAt": "2026-12-07T03:00:00.000Z",
                        "files": [
                            {
                                "url": f"http://{self.headers.get('Host')}/emoji/emogif.gif",
                                "thumbnailUrl": f"http://{self.headers.get('Host')}/emoji/emogif.gif",
                            }
                        ],
                        "emojis": {
                            "emogif": f"http://{self.headers.get('Host')}/emoji/emogif.gif"
                        },
                    },
                    {
                        "id": "tl-note-1",
                        "text": "ひとつめのノート",
                        "cw": None,
                        "createdAt": "2026-12-07T02:00:00.000Z",
                        "files": [],
                        "emojis": {},
                    },
                ],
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

        if path == "/api/drive/files/create":
            # multipart でも JSON でも受ける。ファイル本体は検証しない。
            text = raw.decode("utf-8", "replace")
            if "multipart/form-data" in content_type:
                token = _form_value(text, "i")
                sensitive = _form_value(text, "isSensitive") == "true"
                alt = _form_value(text, "comment")
            else:
                token = request.get("i", "")
                sensitive = bool(request.get("isSensitive"))
                alt = request.get("comment")
            if not token:
                self._json(
                    401,
                    {"error": {"code": "AUTHENTICATION_FAILED", "message": "no token"}},
                )
                return
            self.server.file_count += 1
            file_id = f"stub-file-{self.server.file_count}"
            self._json(
                200,
                {
                    "id": file_id,
                    "name": file_id,
                    "url": f"https://example.com/{file_id}.png",
                    "isSensitive": sensitive,
                    "comment": alt,
                },
            )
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
                        "fileIds": request.get("fileIds") or [],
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
    file_count = 0


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()

    server = StubServer(("0.0.0.0", args.port), Handler)
    print(f"stub misskey on http://0.0.0.0:{args.port}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
