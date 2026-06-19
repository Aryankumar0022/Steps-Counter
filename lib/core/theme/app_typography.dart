import 'package:flutter/material.dart';

class AppTypography {
  const AppTypography._();

  // Change this single value to swap to a custom font family.
  static const _fontFamily = 'Roboto';

  static TextTheme textTheme() => TextTheme(
    displayLarge: _style(57, FontWeight.w400, -0.25),
    displayMedium: _style(45, FontWeight.w400, 0),
    displaySmall: _style(36, FontWeight.w700, 0),
    headlineLarge: _style(32, FontWeight.w600, 0),
    headlineMedium: _style(28, FontWeight.w600, 0),
    headlineSmall: _style(24, FontWeight.w600, 0),
    titleLarge: _style(22, FontWeight.w600, 0),
    titleMedium: _style(16, FontWeight.w600, 0.15),
    titleSmall: _style(14, FontWeight.w600, 0.1),
    bodyLarge: _style(16, FontWeight.w400, 0.5),
    bodyMedium: _style(14, FontWeight.w400, 0.25),
    bodySmall: _style(12, FontWeight.w400, 0.4),
    labelLarge: _style(14, FontWeight.w600, 0.1),
    labelMedium: _style(12, FontWeight.w600, 0.5),
    labelSmall: _style(11, FontWeight.w500, 0.5),
  );

  static TextStyle _style(
    double size,
    FontWeight weight,
    double letterSpacing,
  ) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
  );
}
