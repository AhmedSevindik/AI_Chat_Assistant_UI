import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';

class TypingIndicator
    extends StatelessWidget {

  const TypingIndicator({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Align(

      alignment: Alignment.centerLeft,

      child: Container(

        margin:
        const EdgeInsets.only(
          top: 8,
        ),

        padding:
        const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),

        decoration: BoxDecoration(

          color: AppColors.aiBubble,

          borderRadius:
          BorderRadius.circular(20),
        ),

        child: Text(
          "AI is typing...",

          style: const TextStyle(
            color:
            AppColors.textSecondary,
          ),
        )
            .animate(
          onPlay: (controller) =>
              controller.repeat(),
        )
            .fadeIn(duration: 600.ms)
            .fadeOut(duration: 600.ms),
      ),
    );
  }
}