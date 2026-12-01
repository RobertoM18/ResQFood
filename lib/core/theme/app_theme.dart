import 'package:flutter/material.dart';

import 'app_tokens.dart';

abstract final class AppTheme {
  // Compatibility aliases for consumers of the initial theme.
  static const primary = AppColors.primary;
  static const secondary = AppColors.secondary;
  static const background = AppColors.background;
  static const offer = AppColors.offer;
  static const ink = AppColors.ink;
  static const surface = AppColors.surface;
  static const spacing = AppSpacing.large;
  static const radius = AppLayout.radius;
  static const contentWidth = AppLayout.contentWidth;

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary,
      onPrimary: surface,
      secondary: secondary,
      onSecondary: ink,
      surface: surface,
      onSurface: ink,
      error: AppColors.error,
      onError: surface,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppLayout.controlRadius),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          height: 1.15,
          color: ink,
        ),
        headlineSmall: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 18, height: 1.5, color: ink),
        bodyMedium: TextStyle(fontSize: 16, height: 1.5, color: ink),
        labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppLayout.touchTarget, AppLayout.touchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.large,
            vertical: AppSpacing.medium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppLayout.controlRadius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: border,
        contentPadding: const EdgeInsets.all(AppSpacing.medium),
        errorMaxLines: 4,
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
}
