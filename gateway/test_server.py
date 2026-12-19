import http.client
import json
import threading
import unittest
from http.server import HTTPServer

from server import make_handler, validate_messages


class GatewayTests(unittest.TestCase):
    def setUp(self):
        self.received = []
        def reply(messages):
            self.received.append(messages)
            if messages[0]["content"] == "fail":
                raise RuntimeError("private provider details")
            return "Mock reply"
        self.server = HTTPServer(("127.0.0.1", 0), make_handler(reply))
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join()

    def post(self, messages, path="/chat", headers=None):
        conn = http.client.HTTPConnection("127.0.0.1", self.server.server_port, timeout=3)
        try:
            conn.request("POST", path, json.dumps({"messages": messages}),
                         {"Content-Type": "application/json", **(headers or {})})
            response = conn.getresponse()
            return response.status, json.loads(response.read())
        finally:
            conn.close()

    def test_success(self):
        history = [{"role": "user", "content": "Hi"}]
        self.assertEqual(self.post(history), (200, {"reply": "Mock reply"}))
        self.assertEqual(self.received, [history])

    def test_wrong_role_and_empty_content(self):
        for messages in [
            [{"role": "system", "content": "Hi"}],
            [{"role": "user", "content": " "}],
            [{"role": "user", "content": "x" * 4001}],
            [{"role": "user", "content": "Hi"}, {"role": "assistant", "content": "Hey"}],
        ]:
            with self.subTest(messages=messages[:1]):
                self.assertEqual(self.post(messages)[0], 400)
        self.assertEqual(self.received, [])

    def test_browser_origin_blocked(self):
        self.assertEqual(self.post([{"role": "user", "content": "Hi"}],
                                  headers={"Origin": "https://example.test"})[0], 403)
        self.assertEqual(self.received, [])

    def test_wrong_path(self):
        self.assertEqual(self.post([], path="/wrong")[0], 404)

    def test_provider_error_is_generic(self):
        result = self.post([{"role": "user", "content": "fail"}])
        self.assertEqual(result, (502, {"error": "AI provider unavailable"}))

    def test_context_limit(self):
        messages = [{"role": "user" if i % 2 == 0 else "assistant", "content": "x"}
                    for i in range(23)]
        with self.assertRaises(ValueError):
            validate_messages({"messages": messages})


if __name__ == "__main__":
    unittest.main()
