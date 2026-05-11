import 'package:flutter/material.dart';

import '../../../data/models/message_model.dart';
import '../../../services/ai_service.dart';


class ChatController {

  final TextEditingController
  textController =
  TextEditingController();

  final ScrollController
  scrollController =
  ScrollController();

  final List<MessageModel> messages =
  [];

  bool isTyping = false;

  bool isLoading = false;

  Future<void> sendMessage({
    required VoidCallback refreshUI,
  }) async {

    if (isLoading) return;

    final text =
    textController.text.trim();

    if (text.isEmpty) return;

    messages.add(

      MessageModel(
        text: text,
        isUser: true,
      ),
    );

    isTyping = true;

    isLoading = true;

    textController.clear();

    refreshUI();

    scrollToBottom();

    final aiResponse =
    await AiService.sendMessage(
      text,
    );

    messages.add(

      MessageModel(
        text: aiResponse,
        isUser: false,
      ),
    );

    isTyping = false;

    isLoading = false;

    refreshUI();

    scrollToBottom();
  }

  void scrollToBottom() {

    Future.delayed(

      const Duration(milliseconds: 100),

          () {

        if (scrollController
            .hasClients) {

          scrollController.animateTo(

            scrollController
                .position.maxScrollExtent,

            duration: const Duration(
              milliseconds: 300,
            ),

            curve: Curves.easeOut,
          );
        }
      },
    );
  }
}