import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AiMessageBubble extends StatelessWidget {
  final String message;

  const AiMessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,

      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 280,
        ),

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: AppColors.aiBubble,

          borderRadius: BorderRadius.circular(20),
        ),

        child: Text(
          message,

          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}