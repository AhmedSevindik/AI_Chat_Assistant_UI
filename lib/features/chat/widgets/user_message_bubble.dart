import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class UserMessageBubble extends StatelessWidget {
  final String message;

  const UserMessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,

      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 280,
        ),

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: AppColors.userBubble,

          borderRadius: BorderRadius.circular(20),
        ),

        child: Text(
          message,

          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}