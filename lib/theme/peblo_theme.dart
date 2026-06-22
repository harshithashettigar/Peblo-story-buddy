import 'package:flutter/material.dart';

/// Peblo brand palette — vibrant, warm, child-friendly.
abstract final class PebloColors {
  static const coral = Color(0xFFFF6B35);
  static const purple = Color(0xFF7B2CBF);
  static const skyBlue = Color(0xFF4CC9F0);
  static const cream = Color(0xFFFFF8F0);
  static const mint = Color(0xFF06D6A0);
  static const sunshine = Color(0xFFFFD166);
  static const deepPurple = Color(0xFF3C096C);
  static const softLavender = Color(0xFFE8D5F2);
  static const errorRose = Color(0xFFFF5C8A);
}

abstract final class PebloTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: PebloColors.purple,
        primary: PebloColors.purple,
        secondary: PebloColors.coral,
        surface: PebloColors.cream,
      ),
      scaffoldBackgroundColor: PebloColors.cream,
      fontFamily: 'Roboto',
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineMedium: const TextStyle(
          fontWeight: FontWeight.w800,
          color: PebloColors.deepPurple,
          letterSpacing: -0.5,
        ),
        titleLarge: const TextStyle(
          fontWeight: FontWeight.w700,
          color: PebloColors.deepPurple,
        ),
        bodyLarge: const TextStyle(
          fontSize: 17,
          height: 1.5,
          color: Color(0xFF2D1B4E),
        ),
        labelLarge: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PebloColors.coral,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: PebloColors.coral.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
