import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Colour Palette ────────────────────────────────────────────────────────────
class AppColors {
  // Brand
  static const Color primary = Color(0xFF1A73E8); // Google-blue, feels modern
  static const Color primaryDark = Color(0xFF4A90E2); // softer blue on dark bg

  // Surfaces — Light
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightCard = Colors.white;
  static const Color lightAppBar = Colors.white;

  // Surfaces — Dark
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF1E1E1E);
  static const Color darkAppBar = Color(0xFF1A1A1A);

  // Text
  static const Color lightText = Color(0xFF1C1C1E);
  static const Color lightSubText = Color(0xFF6E6E73);
  static const Color darkText = Color(0xFFF2F2F7);
  static const Color darkSubText = Color(0xFFAEAEB2);

  // Accent
  static const Color accent = Color(0xFFFF6B35);
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);

  // Divider
  static const Color lightDivider = Color(0xFFE5E5EA);
  static const Color darkDivider = Color(0xFF2C2C2E);
}

// ─── Light Theme ──────────────────────────────────────────────────────────────
ThemeData lightTheme() {
  final baseTheme = ThemeData.light();
  return ThemeData(
    brightness: Brightness.light,
    textTheme: _buildTextTheme(baseTheme),
    scaffoldBackgroundColor: AppColors.lightBackground,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.lightCard,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSurface: AppColors.lightText,
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: AppColors.lightAppBar,
      foregroundColor: AppColors.lightText,
      titleTextStyle: GoogleFonts.roboto(
        color: AppColors.lightText,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: const IconThemeData(color: AppColors.lightText),
    ),
    cardTheme: CardThemeData(
      color: AppColors.lightCard,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    dividerColor: AppColors.lightDivider,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.lightDivider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.lightDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.lightBackground,
      selectedColor: AppColors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

// ─── Dark Theme ───────────────────────────────────────────────────────────────
ThemeData darkTheme() {
  final baseTheme = ThemeData.dark();
  return ThemeData(
    brightness: Brightness.dark,
    textTheme: _buildTextTheme(baseTheme),
    scaffoldBackgroundColor: AppColors.darkBackground,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryDark,
      secondary: AppColors.accent,
      surface: AppColors.darkCard,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSurface: AppColors.darkText,
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: AppColors.darkAppBar,
      foregroundColor: AppColors.darkText,
      titleTextStyle: GoogleFonts.roboto(
        color: AppColors.darkText,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: const IconThemeData(color: AppColors.darkText),
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkCard,
      elevation: 2,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
    ),
    dividerColor: AppColors.darkDivider,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.darkDivider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.darkDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryDark, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.darkCard,
      selectedColor: AppColors.primaryDark,
      labelStyle: TextStyle(color: AppColors.darkText),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

// ─── Combining TextThemes ─────────────────────────────────────────────────────
TextTheme _buildTextTheme(ThemeData baseTheme) {
  final baseTextTheme = GoogleFonts.sourceSans3TextTheme(baseTheme.textTheme);
  final robotoTextTheme = GoogleFonts.robotoTextTheme(baseTheme.textTheme);

  return baseTextTheme.copyWith(
    displayLarge: robotoTextTheme.displayLarge,
    displayMedium: robotoTextTheme.displayMedium,
    displaySmall: robotoTextTheme.displaySmall,
    headlineLarge: robotoTextTheme.headlineLarge,
    headlineMedium: robotoTextTheme.headlineMedium,
    headlineSmall: robotoTextTheme.headlineSmall,
    titleLarge: robotoTextTheme.titleLarge,
    titleMedium: robotoTextTheme.titleMedium,
    titleSmall: robotoTextTheme.titleSmall,
  );
}
