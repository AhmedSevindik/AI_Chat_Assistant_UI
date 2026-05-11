import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';

class MessageBubble extends StatelessWidget {

  final String message;

  final Color color;

  final Alignment alignment;

  final Color textColor;

  const MessageBubble({
    super.key,
    required this.message,
    required this.color,
    required this.alignment,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {

    return Align(

      alignment: alignment,

      child: Container(

        constraints: const BoxConstraints(
          maxWidth:
          AppSizes.bubbleMaxWidth,
        ),

        padding: const EdgeInsets.all(
          AppSizes.md,
        ),

        decoration: BoxDecoration(

          color: color,

          borderRadius:
          BorderRadius.circular(
            AppSizes.radiusMd,
          ),
        ),

        child: Text(

          message,

          style: TextStyle(
            color: textColor,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}