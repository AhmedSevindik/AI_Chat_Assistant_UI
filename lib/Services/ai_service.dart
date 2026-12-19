import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/models/message_model.dart';

class ChatException implements Exception {
  const ChatException(this.message);
  final String message;
}

/// The client never stores a provider API key. The gateway owns credentials.
class AiService {
  AiService({
    String endpoint = const String.fromEnvironment('CHAT_API_URL'),
    http.Client? client,
    Duration timeout = const Duration(seconds: 45),
  }) : _endpoint = endpoint.trim(),
       _client = client ?? http.Client(),
       _timeout = timeout;

  final String _endpoint;
  final http.Client _client;
  final Duration _timeout;

  bool get isDemo => _endpoint.isEmpty;

  Future<String> sendMessage(List<MessageModel> history) async {
    if (history.isEmpty || !history.last.isUser) {
      throw const ChatException('A user message is required.');
    }
    // Keep at most ten completed turns and the current user message.
    final recent = history.length > 21
        ? history.sublist(history.length - 21)
        : history;
    if (isDemo) {
      return 'Demo reply • ${recent.where((m) => m.isUser).length} '
          'user message(s) in context. This is a local preview, not AI.';
    }

    final uri = Uri.tryParse(_endpoint);
    final loopback = uri?.host == '127.0.0.1' || uri?.host == 'localhost';
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.scheme != 'https' && !(uri.scheme == 'http' && loopback))) {
      throw const ChatException('Configure an HTTPS chat gateway.');
    }

    try {
      final request = http.Request('POST', uri)
        ..followRedirects = false
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode({
          'messages': [
            for (final message in recent)
              {
                'role': message.isUser ? 'user' : 'assistant',
                'content': message.text,
              },
          ],
        });
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
      if (response.statusCode != 200) {
        throw ChatException(
          response.statusCode == 429
              ? 'Rate limit reached. Try again later.'
              : 'The chat gateway is unavailable. Try again.',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic> ||
          data['reply'] is! String ||
          (data['reply'] as String).trim().isEmpty) {
        throw const ChatException('Invalid response from the gateway.');
      }
      return (data['reply'] as String).trim();
    } on TimeoutException {
      throw const ChatException('The request timed out. Try again.');
    } on http.ClientException {
      throw const ChatException('Connection failed. Check your network.');
    } on FormatException {
      throw const ChatException('Invalid response from the gateway.');
    }
  }

  void close() => _client.close();
}
