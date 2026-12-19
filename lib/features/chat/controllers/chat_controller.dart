import 'package:flutter/material.dart';

import '../../../data/models/message_model.dart';
import '../../../Services/ai_service.dart';

class ChatController extends ChangeNotifier {
  ChatController({AiService? service}) : _service = service ?? AiService();

  final AiService _service;
  final textController = TextEditingController();
  final scrollController = ScrollController();
  final List<MessageModel> _messages = [];
  bool _disposed = false;
  bool _isLoading = false;
  String? _error;

  List<MessageModel> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  bool get isTyping => _isLoading;
  bool get isDemo => _service.isDemo;
  String? get error => _error;

  Future<void> sendMessage() async {
    if (_disposed || _isLoading || _error != null) return;
    final text = textController.text.trim();
    if (text.isEmpty || text.length > 4000) return;
    _messages.add(MessageModel(text: text, isUser: true));
    textController.clear();
    await _requestReply();
  }

  Future<void> retry() async {
    if (_disposed || _isLoading || _error == null) return;
    await _requestReply();
  }

  Future<void> _requestReply() async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final reply = await _service.sendMessage(List.of(_messages));
      if (_disposed) return;
      _messages.add(MessageModel(text: reply, isUser: false));
    } on ChatException catch (failure) {
      if (!_disposed) _error = failure.message;
    } catch (_) {
      if (!_disposed) _error = 'Unexpected error. Try again.';
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void discardFailedMessage() {
    if (_disposed || _isLoading || _error == null) return;
    _messages.removeLast();
    _error = null;
    notifyListeners();
  }

  void clear() {
    if (_disposed || _isLoading) return;
    _messages.clear();
    _error = null;
    textController.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _service.close();
    textController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
