import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const primary = Color(0xFF206A45);
  static const secondary = Color(0xFFA8DFA2);
  static const background = Color(0xFFF6F5EE);
  static const offer = Color(0xFFF5AD45);
  static const ink = Color(0xFF202C26);
  static const surface = Colors.white;
  static const spacing = 24.0;
  static const radius = 24.0;
  static const contentWidth = 640.0;
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary,
      onPrimary: surface,
      secondary: secondary,
      onSecondary: ink,
      surface: surface,
      onSurface: ink,
    ),
    scaffoldBackgroundColor: background,
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      bodyLarge: TextStyle(fontSize: 18, height: 1.5, color: ink),
      bodyMedium: TextStyle(fontSize: 16, height: 1.5, color: ink),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}
