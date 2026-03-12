import 'package:flutter/material.dart';

// ─── Zenith Design Tokens ────────────────────────────────────────────────────

class ZenithColors {
  ZenithColors._();

  static const background = Color(0xFF07090F);
  static const card       = Color(0xFF0D1117);
  static const border     = Color(0xFF1E2A3A);
  static const accent     = Color(0xFFa78bfa);
  static const cyan       = Color(0xFF67e8f9);
  static const green      = Color(0xFF6ee7b7);
  static const textPrimary = Color(0xFFE2E8F0);
  static const textMuted  = Color(0xFF4B5563);
  static const dim        = Color(0xFF1F2937);

  // Priority colours
  static const priorityHigh   = Color(0xFFf87171);
  static const priorityMedium = Color(0xFFfbbf24);
  static const priorityLow    = Color(0xFF4ade80);
}

class ZenithTheme {
  ZenithTheme._();

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ZenithColors.background,
    cardColor: ZenithColors.card,
    colorScheme: const ColorScheme.dark(
      surface: ZenithColors.background,
      primary: ZenithColors.accent,
      secondary: ZenithColors.cyan,
      onPrimary: ZenithColors.background,
      onSurface: ZenithColors.textPrimary,
    ),
    dividerColor: ZenithColors.border,
    fontFamily: 'DM Mono',
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Syne',
        fontWeight: FontWeight.w800,
        color: ZenithColors.textPrimary,
        fontSize: 32,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Syne',
        fontWeight: FontWeight.w700,
        color: ZenithColors.textPrimary,
        fontSize: 24,
      ),
      bodyLarge: TextStyle(color: ZenithColors.textPrimary, fontSize: 14),
      bodyMedium: TextStyle(color: ZenithColors.textMuted, fontSize: 12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ZenithColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: ZenithColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: ZenithColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: ZenithColors.accent, width: 1.5),
      ),
      hintStyle: const TextStyle(color: ZenithColors.textMuted),
      labelStyle: const TextStyle(color: ZenithColors.textMuted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ZenithColors.accent,
        foregroundColor: ZenithColors.background,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: ZenithColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Syne',
        fontWeight: FontWeight.w700,
        color: ZenithColors.textPrimary,
        fontSize: 18,
      ),
      iconTheme: IconThemeData(color: ZenithColors.textPrimary),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ZenithColors.card,
      selectedItemColor: ZenithColors.accent,
      unselectedItemColor: ZenithColors.textMuted,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
