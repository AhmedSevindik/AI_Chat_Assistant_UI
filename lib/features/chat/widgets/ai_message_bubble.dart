import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

import 'message_bubble.dart';

class AiMessageBubble
    extends StatelessWidget {

  final String message;

  const AiMessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {

    return MessageBubble(

      message: message,

      color: AppColors.aiBubble,

      alignment: Alignment.centerLeft,

      textColor:
      AppColors.textPrimary,
    );
  }
}