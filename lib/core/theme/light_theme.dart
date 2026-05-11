import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LightTheme {

  static ThemeData theme = ThemeData(

    brightness: Brightness.light,

    scaffoldBackgroundColor:
    Colors.white,

    textTheme:
    GoogleFonts.poppinsTextTheme(),

    appBarTheme: const AppBarTheme(

      backgroundColor: Colors.white,

      foregroundColor: Colors.black,

      elevation: 0,
    ),

    inputDecorationTheme:
    InputDecorationTheme(

      filled: true,

      fillColor:
      Colors.grey.shade100,

      border: OutlineInputBorder(

        borderRadius:
        BorderRadius.circular(18),

        borderSide: BorderSide.none,
      ),
    ),
  );
}