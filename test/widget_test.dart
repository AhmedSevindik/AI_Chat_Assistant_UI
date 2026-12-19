import 'dart:async';
import 'dart:convert';

import 'package:ai_chat_assistant_ui/Services/ai_service.dart';
import 'package:ai_chat_assistant_ui/data/models/message_model.dart';
import 'package:ai_chat_assistant_ui/features/chat/controllers/chat_controller.dart';
import 'package:ai_chat_assistant_ui/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

MessageModel user(String text) => MessageModel(text: text, isUser: true);
MessageModel assistant(String text) =>
    MessageModel(text: text, isUser: false);

void main() {
  testWidgets('offline demo sends and clears a conversation', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Offline demo'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsOneWidget);
    expect(find.textContaining('Demo reply'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear conversation'));
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsNothing);
  });

  test('gateway sends role-tagged history without credentials', () async {
    final service = AiService(
      endpoint: 'https://example.test/chat',
      client: MockClient((request) async {
        expect(request.headers.containsKey('authorization'), isFalse);
        expect(jsonDecode(request.body), {
          'messages': [
            {'role': 'user', 'content': 'Hello'},
            {'role': 'assistant', 'content': 'Hi'},
            {'role': 'user', 'content': 'Again'},
          ],
        });
        return http.Response('{"reply":"Done"}', 200);
      }),
    );
    addTearDown(service.close);
    expect(await service.sendMessage([user('Hello'), assistant('Hi'), user('Again')]), 'Done');
  });

  test('gateway limits context to ten completed turns', () async {
    final service = AiService(
      endpoint: 'https://example.test/chat',
      client: MockClient((request) async {
        final messages = jsonDecode(request.body)['messages'] as List;
        expect(messages.length, 21);
        expect(messages.first['content'], 'u2');
        expect(messages.last['content'], 'latest');
        return http.Response('{"reply":"Done"}', 200);
      }),
    );
    addTearDown(service.close);
    expect(await service.sendMessage([
      for (var i = 0; i < 12; i++) ...[user('u$i'), assistant('a$i')],
      user('latest'),
    ]), 'Done');
  });

  for (final status in [429, 500]) {
    test('gateway rejects HTTP $status without leaking response', () async {
      final service = AiService(
        endpoint: 'https://example.test/chat',
        client: MockClient((_) async => http.Response('private upstream detail', status)),
      );
      addTearDown(service.close);
      await expectLater(service.sendMessage([user('Hello')]),
          throwsA(isA<ChatException>().having((e) => e.message, 'message',
              isNot(contains('private upstream detail')))));
    });
  }

  test('gateway handles malformed JSON', () async {
    final service = AiService(
      endpoint: 'https://example.test/chat',
      client: MockClient((_) async => http.Response('not JSON', 200)),
    );
    addTearDown(service.close);
    await expectLater(service.sendMessage([user('Hello')]), throwsA(isA<ChatException>()));
  });

  test('gateway times out', () async {
    final completion = Completer<http.Response>();
    final service = AiService(
      endpoint: 'https://example.test/chat',
      timeout: Duration.zero,
      client: MockClient((_) => completion.future),
    );
    addTearDown(service.close);
    await expectLater(service.sendMessage([user('Hello')]), throwsA(isA<ChatException>()));
    completion.complete(http.Response('{"reply":"Late"}', 200));
  });

  test('controller retries without duplicating failed user message', () async {
    var attempts = 0;
    final controller = ChatController(service: AiService(
      endpoint: 'https://example.test/chat',
      client: MockClient((_) async {
        attempts++;
        return attempts == 1
            ? http.Response('failed', 500)
            : http.Response('{"reply":"Recovered"}', 200);
      }),
    ));
    addTearDown(controller.dispose);
    controller.textController.text = 'Hello';
    await controller.sendMessage();
    expect(controller.error, isNotNull);
    expect(controller.messages.length, 1);
    await controller.retry();
    expect(controller.error, isNull);
    expect(controller.messages.map((m) => m.text), ['Hello', 'Recovered']);
    expect(attempts, 2);
  });

  test('controller ignores blank and concurrent sends, disposal is safe', () async {
    final completion = Completer<http.Response>();
    final controller = ChatController(service: AiService(
      endpoint: 'https://example.test/chat',
      client: MockClient((_) => completion.future),
    ));
    controller.textController.text = '  ';
    await controller.sendMessage();
    expect(controller.messages, isEmpty);
    controller.textController.text = 'First';
    final pending = controller.sendMessage();
    controller.textController.text = 'Second';
    await controller.sendMessage();
    expect(controller.messages.length, 1);
    controller.dispose();
    completion.complete(http.Response('{"reply":"Late"}', 200));
    await pending;
  });
}
