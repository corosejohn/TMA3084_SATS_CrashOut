import 'package:flutter/material.dart';

class SatsColors {
  static const Color background = Color(0xFFFCFBFB);
  static const Color primary = Color(0xFF0BB0CF);
  static const Color highlight = Color(0xFFC6ED58);
  static const Color dark = Color(0xFF3E2F59);

  static const Color softCyanPill = Color(0xFFE6F6F9);
  static const Color errorTint = Color(0xFFFDE8E8);
  static const Color errorBorder = Color(0xFFE5989B);
  static const Color borderGray = Color(0xFFDADCE0);
  static const Color mutedText = Color(0xFF6B6578);
  static const Color cardWhite = Color(0xFFFFFFFF);
}

ThemeData buildSatsTheme() {
  final baseScheme = ColorScheme.fromSeed(
    seedColor: SatsColors.primary,
    primary: SatsColors.primary,
    secondary: SatsColors.dark,
    surface: SatsColors.background,
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: SatsColors.background,
    colorScheme: baseScheme,
    textTheme: const TextTheme().apply(
      bodyColor: SatsColors.dark,
      displayColor: SatsColors.dark,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SatsColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
  );
}