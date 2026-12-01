import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF206A45);
  static const secondary = Color(0xFFA8DFA2);
  static const background = Color(0xFFF6F5EE);
  static const offer = Color(0xFFF5AD45);
  static const ink = Color(0xFF202C26);
  static const surface = Colors.white;
  static const error = Color(0xFFB3261E);
}

abstract final class AppSpacing {
  static const small = 8.0;
  static const medium = 16.0;
  static const large = 24.0;
  static const section = 48.0;
}

abstract final class AppLayout {
  static const radius = 24.0;
  static const controlRadius = 16.0;
  static const touchTarget = 48.0;
  static const compactBreakpoint = 600.0;
  static const contentWidth = 960.0;
  static double padding(double width) =>
      width < compactBreakpoint ? AppSpacing.medium : AppSpacing.section;
}
