import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../controllers/chat_controller.dart';
import '../widgets/ai_message_bubble.dart';
import '../widgets/user_message_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/animated_background.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final chatController = ChatController();

  @override
  void initState() {
    super.initState();
    chatController.addListener(_refresh);
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !chatController.scrollController.hasClients) return;
      chatController.scrollController.animateTo(
        chatController.scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    chatController.removeListener(_refresh);
    chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = chatController.messages;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Assistant'),
            Text(
              chatController.isDemo ? 'Offline demo' : 'Gateway mode',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear conversation',
            onPressed: chatController.isLoading ? null : chatController.clear,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? Center(
                        child: Text(
                          chatController.isDemo
                              ? 'Try the chat demo. No API key required.'
                              : 'Start a conversation.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        controller: chatController.scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length +
                            (chatController.isTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == messages.length) {
                            return const TypingIndicator();
                          }
                          final message = messages[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: (message.isUser
                                    ? UserMessageBubble(message: message.text)
                                    : AiMessageBubble(message: message.text))
                                .animate()
                                .fade(duration: 300.ms)
                                .slideY(begin: 0.2, end: 0, duration: 300.ms),
                          );
                        },
                      ),
              ),
              if (chatController.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Text(
                        chatController.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: chatController.discardFailedMessage,
                            child: const Text('Discard'),
                          ),
                          TextButton(
                            onPressed: chatController.retry,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: chatController.textController,
                        maxLength: 4000,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => chatController.sendMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filled(
                      tooltip: 'Send message',
                      onPressed: chatController.isLoading ||
                              chatController.error != null
                          ? null
                          : chatController.sendMessage,
                      icon: chatController.isLoading
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
