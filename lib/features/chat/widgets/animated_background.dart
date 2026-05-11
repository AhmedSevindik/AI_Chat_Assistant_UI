import 'package:flutter/material.dart';

class AnimatedBackground
    extends StatelessWidget {

  final Widget child;

  const AnimatedBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      decoration: const BoxDecoration(

        gradient: LinearGradient(

          begin: Alignment.topLeft,

          end: Alignment.bottomRight,

          colors: [

            Color(0xFF0F172A),

            Color(0xFF111827),

            Color(0xFF020617),
          ],
        ),
      ),

      child: child,
    );
  }
}