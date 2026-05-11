import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

import 'message_bubble.dart';

class UserMessageBubble
    extends StatelessWidget {

  final String message;

  const UserMessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {

    return MessageBubble(

      message: message,

      color: AppColors.userBubble,

      alignment:
      Alignment.centerRight,

      textColor: Colors.white,
    );
  }
}