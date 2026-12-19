# AI Chat Assistant UI

![Chat quality](https://github.com/AhmedSevindik/AI_Chat_Assistant_UI/actions/workflows/ci.yml/badge.svg)

A Flutter chat client with animated dark-mode messaging, offline demonstration, and an optional server-side OpenRouter connection.

<img src="screenshots/ss.png" width="300" alt="Original chat UI preview">

## Features

- Send messages, display typing state, and automatically scroll to the latest reply.
- Keep the conversation in memory; send up to ten completed turns and the current message to the gateway.
- Recover failed requests with retry or discard, without inserting errors into AI history.
- Clear the current conversation.
- Run the UI without a key or network connection in clearly labeled demo mode.

## Quick start

Requires Flutter with Dart 3.10.4 or later.

```sh
git clone https://github.com/AhmedSevindik/AI_Chat_Assistant_UI.git
cd AI_Chat_Assistant_UI
flutter pub get
flutter run
```

The default demo uses deterministic mock replies, **not actual AI**.

## Connect real AI locally

The included Python 3 gateway is a development example for desktop use. It binds to loopback only, validates request history, and keeps the provider credentials outside the Flutter app.

In one terminal:

```sh
python gateway/server.py
```

Enter your OpenRouter API key at the hidden prompt and a valid model ID (for example, `openrouter/free` subject to availability). Alternatively, set `OPENROUTER_API_KEY` and `OPENROUTER_MODEL` in the gateway process environment. Never commit credentials.

In another terminal, from a desktop Flutter environment:

```sh
flutter run -d windows --dart-define=CHAT_API_URL=http://127.0.0.1:8765/chat
```

For Linux use `-d linux`. The local gateway intentionally blocks browser-origin requests and is not intended for mobile-device or web access. A separately secured HTTPS gateway is needed for those deployments.

### Gateway contract

`POST /chat` accepts JSON with a `messages` array of alternating user/assistant entries, ending with a user entry. Returns `{"reply":"..." }` on success. The Flutter client sends no provider credential.

Chat history stays in app memory until cleared or the app closes. In gateway mode, recent messages are sent to the gateway and forwarded to the AI provider; do not submit sensitive data.

## Architecture

```text
ChatScreen -> ChatController -> AiService
                                  |
                       demo or HTTP gateway
                                  |
                         OpenRouter (optional)
```

The local gateway is deliberately not a production deployment. Before exposing any gateway publicly, add authentication, authorization, rate limits, budget controls, and HTTPS. The project does not implement persistent conversations or streaming.

## Quality checks

```sh
flutter analyze
flutter test
python -m unittest discover -s gateway -p 'test_*.py'
```

Tests exercise the offline UI, bounded conversation history, HTTP errors, malformed responses, timeouts, retry, concurrent sends, disposal, and the local gateway contract. No API credentials or live AI requests are needed for these tests.

## Stack

Flutter / Dart · HTTP · Flutter Animate · Python standard library · OpenRouter (optional)
