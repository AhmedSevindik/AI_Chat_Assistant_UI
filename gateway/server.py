"""Local development gateway. Do not expose this HTTP server publicly."""
import getpass
import http.client
import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer

MAX_BODY = 512 * 1024
MAX_REPLY = 16_000
HOST = "127.0.0.1"
PORT = 8765


def validate_messages(payload):
    if not isinstance(payload, dict):
        raise ValueError("Expected an object")
    messages = payload.get("messages")
    if not isinstance(messages, list) or not 1 <= len(messages) <= 21:
        raise ValueError("Invalid history length")
    if len(messages) % 2 != 1:
        raise ValueError("History must end with a user message")
    clean = []
    for index, item in enumerate(messages):
        role = "user" if index % 2 == 0 else "assistant"
        limit = 4000 if role == "user" else MAX_REPLY
        if (
            not isinstance(item, dict)
            or item.get("role") != role
            or not isinstance(item.get("content"), str)
            or not item["content"].strip()
            or len(item["content"]) > limit
        ):
            raise ValueError("Invalid message")
        clean.append({"role": role, "content": item["content"]})
    return clean


def openrouter_reply(messages, api_key, model):
    """Fixed upstream and HTTPS; never follow provider redirects."""
    connection = http.client.HTTPSConnection("openrouter.ai", timeout=30)
    try:
        body = json.dumps({
            "model": model,
            "messages": messages,
            "max_tokens": 1024,
            "stream": False,
        }).encode("utf-8")
        connection.request("POST", "/api/v1/chat/completions", body, {
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        })
        response = connection.getresponse()
        if response.status != 200:
            raise RuntimeError("Upstream request failed")
        raw = response.read(MAX_BODY + 1)
        if len(raw) > MAX_BODY:
            raise RuntimeError("Upstream response too large")
        reply = json.loads(raw)["choices"][0]["message"]["content"]
        if not isinstance(reply, str) or not reply.strip() or len(reply) > MAX_REPLY:
            raise RuntimeError("Invalid upstream reply")
        return reply.strip()
    finally:
        connection.close()


def make_handler(reply_fn):
    class Handler(BaseHTTPRequestHandler):
        def setup(self):
            super().setup()
            self.connection.settimeout(10)

        def log_message(self, *args):
            # Never log chat content or credentials.
            pass

        def respond(self, status, data):
            body = json.dumps(data).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(body)

        def do_POST(self):
            # No browser origins or public interface: this is desktop-local.
            if self.headers.get("Origin") is not None or self.headers.get("Host") not in (
                f"{HOST}:{PORT}", f"localhost:{PORT}",
                f"{HOST}:{self.server.server_port}", f"localhost:{self.server.server_port}",
            ):
                self.respond(403, {"error": "Forbidden"})
                return
            if self.path != "/chat":
                self.respond(404, {"error": "Not found"})
                return
            if self.headers.get_content_type() != "application/json":
                self.respond(415, {"error": "JSON required"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                if not 0 < length <= MAX_BODY:
                    self.respond(413, {"error": "Invalid body length"})
                    return
                raw = self.rfile.read(length)
                if len(raw) != length:
                    raise ValueError("Incomplete body")
                messages = validate_messages(json.loads(raw))
            except (ValueError, UnicodeError, TimeoutError):
                self.respond(400, {"error": "Invalid chat request"})
                return
            try:
                reply = reply_fn(messages)
            except Exception:
                self.respond(502, {"error": "AI provider unavailable"})
                return
            self.respond(200, {"reply": reply})

    return Handler


def main():
    api_key = os.environ.get("OPENROUTER_API_KEY") or getpass.getpass("OpenRouter API key: ")
    model = os.environ.get("OPENROUTER_MODEL") or input("OpenRouter model ID: ").strip()
    if not api_key.strip() or not model:
        raise SystemExit("An API key and model ID are required.")
    handler = make_handler(lambda messages: openrouter_reply(messages, api_key, model))
    with HTTPServer((HOST, PORT), handler) as server:
        print(f"Local gateway listening at http://{HOST}:{PORT}/chat")
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
