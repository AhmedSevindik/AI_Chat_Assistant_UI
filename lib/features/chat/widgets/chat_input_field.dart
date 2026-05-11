import 'package:flutter/material.dart';

class ChatInputField
    extends StatelessWidget {

  final TextEditingController
  controller;

  final VoidCallback onSend;

  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {

    return TextField(

      controller: controller,

      onSubmitted: (_) => onSend(),

      decoration: const InputDecoration(

        hintText:
        "Type a message...",
      ),
    );
  }
}