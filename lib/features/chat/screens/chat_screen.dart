import 'package:flutter/material.dart';

import '../widgets/ai_message_bubble.dart';
import '../widgets/user_message_bubble.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Assistant"),
        centerTitle: false,
      ),

      body: SafeArea(
        child: Column(
          children: [

            /// CHAT AREA
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: const [

                  AiMessageBubble(
                    message: "Hello Ahmed, how can I help you today?",
                  ),

                  SizedBox(height: 12),

                  UserMessageBubble(
                    message: "Create a modern mobile UI.",
                  ),

                  SizedBox(height: 12),

                  AiMessageBubble(
                    message:
                    "Sure. Let's design something clean and futuristic.",
                  ),
                ],
              ),
            ),

            /// INPUT AREA
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [

                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  CircleAvatar(
                    radius: 26,
                    child: Icon(Icons.send),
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