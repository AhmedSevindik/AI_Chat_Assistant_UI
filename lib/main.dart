import 'package:flutter/material.dart';

import 'core/theme/dark_theme.dart';

import 'features/chat/screens/chat_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {

  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      theme: DarkTheme.theme,

      home: const ChatScreen(),
    );
  }
}