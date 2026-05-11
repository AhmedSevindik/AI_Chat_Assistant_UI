import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../controllers/chat_controller.dart';

import '../widgets/ai_message_bubble.dart';
import '../widgets/user_message_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/top_bar.dart';
import '../widgets/chat_input_field.dart';
import '../widgets/animated_background.dart';

class ChatScreen extends StatefulWidget {

  const ChatScreen({
    super.key,
  });

  @override
  State<ChatScreen> createState() =>
      _ChatScreenState();
}

class _ChatScreenState
    extends State<ChatScreen> {

  final ChatController chatController =
  ChatController();

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar:const TopBar(),

      body: AnimatedBackground(
        child: Column(
        
          children: [
        
            /// CHAT AREA
            Expanded(
        
              child: ListView.builder(
        
                controller:
                chatController
                    .scrollController,
        
                padding:
                const EdgeInsets.all(16),
        
                itemCount:
        
                chatController.messages.length +
        
                    (chatController.isTyping
                        ? 1
                        : 0),
        
                itemBuilder:
                    (context, index) {
        
                  if (chatController.isTyping &&
                      index ==
                          chatController
                              .messages
                              .length) {
        
                    return const TypingIndicator();
                  }
        
                  final message =
                  chatController
                      .messages[index];
        
                  return Padding(
        
                    padding:
                    const EdgeInsets.only(
                      bottom: 12,
                    ),
        
                    child: (
        
                        message.isUser
        
                            ? UserMessageBubble(
                          message:
                          message.text,
                        )
        
                            : AiMessageBubble(
                          message:
                          message.text,
                        )
        
                    )
                        .animate()
                        .fade(
                      duration: 300.ms,
                    )
                        .slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 300.ms,
                    ),
                  );
                },
              ),
            ),
        
            /// INPUT AREA
            Padding(
        
              padding:
              const EdgeInsets.all(16),
        
              child: Row(
        
                children: [

                  Expanded(

                    child: ChatInputField(

                      controller:
                      chatController
                          .textController,

                      onSend: () {

                        chatController.sendMessage(

                          refreshUI: () {

                            setState(() {});
                          },
                        );
                      },
                    ),
                  ),
        
                  const SizedBox(width: 12),
        
                  GestureDetector(
        
                    onTap:
        
                    chatController.isLoading
        
                        ? null
        
                        : () {
        
                      chatController
                          .sendMessage(
        
                        refreshUI: () {
        
                          setState(() {});
                        },
                      );
                    },
        
                    child: CircleAvatar(
        
                      radius: 26,
        
                      child:
        
                      chatController.isLoading
        
                          ? const Padding(
        
                        padding:
                        EdgeInsets.all(
                          12,
                        ),
        
                        child:
                        CircularProgressIndicator(
        
                          color:
                          Colors.white,
        
                          strokeWidth: 2,
                        ),
                      )
        
                          : const Icon(
                        Icons.send,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}