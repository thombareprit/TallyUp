import 'package:flutter/material.dart';

class TallyTheme {
  // Brand Colors
  static const Color primaryBlue = Color(0xFF1A237E);
  static const Color creditGreen = Color(0xFF2E7D32);
  static const Color debitRed = Color(0xFFC62828);

  static ThemeData lightTheme = ThemeData(
    primaryColor: primaryBlue,
    scaffoldBackgroundColor: const Color(0xFFF8F9FA),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: primaryBlue),
      titleTextStyle: TextStyle(color: primaryBlue, fontSize: 20, fontWeight: FontWeight.bold),
    ),
    // This makes it easy for the BE dev to style text globally
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
      bodyMedium: TextStyle(fontSize: 16, color: Colors.black87),
    ),
  );
}