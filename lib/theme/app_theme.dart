
import 'package:flutter/material.dart';

class AppColors {
  // =========================
  // LIGHT MODE - SKY OCEAN CORAL
  // =========================
  static const Color sky = Color(0xFFEAF4FB);
  static const Color ocean = Color(0xFF0B4A6F);
  static const Color coral = Color(0xFFFF6B5A);

  static const Color textDark = Color(0xFF243B4A);
  static const Color textMuted = Color(0xFF8496A3);

  static const Color softOcean = Color(0xFFDCEBF4);
  static const Color softCoral = Color(0xFFFFEEE9);
  static const Color softBlue = Color(0xFFE7F0F8);

  // =========================
  // DARK MODE
  // =========================
  static const Color darkBackground = Color(0xFF101E29);
  static const Color darkSurface = Color(0xFF1B2D3A);
  static const Color darkOcean = Color(0xFF70B9D8);
  static const Color darkCoral = Color(0xFFFF8B7D);

  static const Color darkText = Color(0xFFF1F6FA);
  static const Color darkTextMuted = Color(0xFFA6B8C5);

  static const Color darkSoftOcean = Color(0xFF294354);
  static const Color darkSoftCoral = Color(0xFF493532);
  static const Color darkSoftBlue = Color(0xFF243B4C);

  // =========================
  // COMPATIBILITY - WARNA LAMA
  // Agar halaman lama tetap kompatibel
  // =========================
  static const Color primary = ocean;
  static const Color secondary = softOcean;
  static const Color background = sky;
}

// ==========================================
// LIGHT THEME
// ==========================================
ThemeData get appTheme {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.sky,

    colorScheme: const ColorScheme.light(
      primary: AppColors.ocean,
      secondary: AppColors.coral,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textDark,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sky,
      foregroundColor: AppColors.textDark,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.softOcean,
      thickness: 1,
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(
        color: AppColors.textDark,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textDark,
      ),
      bodySmall: TextStyle(
        color: AppColors.textMuted,
      ),
      titleLarge: TextStyle(
        color: AppColors.textDark,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: TextStyle(
        color: AppColors.textDark,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: TextStyle(
        color: AppColors.textDark,
        fontWeight: FontWeight.w600,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ocean,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(
        color: AppColors.textMuted,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.softOcean,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.softOcean,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.ocean,
          width: 1.5,
        ),
      ),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.ocean;
        }
        return Colors.grey;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.softOcean;
        }
        return Colors.black12;
      }),
    ),
  );
}

// ==========================================
// DARK THEME
// ==========================================
ThemeData get darkAppTheme {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,

    colorScheme: const ColorScheme.dark(
      primary: AppColors.darkOcean,
      secondary: AppColors.darkCoral,
      surface: AppColors.darkSurface,
      onPrimary: AppColors.darkBackground,
      onSecondary: AppColors.darkBackground,
      onSurface: AppColors.darkText,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      foregroundColor: AppColors.darkText,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),

    cardTheme: CardThemeData(
      color: AppColors.darkSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.darkSoftOcean,
      thickness: 1,
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(
        color: AppColors.darkText,
      ),
      bodyMedium: TextStyle(
        color: AppColors.darkText,
      ),
      bodySmall: TextStyle(
        color: AppColors.darkTextMuted,
      ),
      titleLarge: TextStyle(
        color: AppColors.darkText,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: TextStyle(
        color: AppColors.darkText,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: TextStyle(
        color: AppColors.darkText,
        fontWeight: FontWeight.w600,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkOcean,
        foregroundColor: AppColors.darkBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      hintStyle: const TextStyle(
        color: AppColors.darkTextMuted,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.darkSoftOcean,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.darkSoftOcean,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.darkOcean,
          width: 1.5,
        ),
      ),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.darkOcean;
        }
        return Colors.grey;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.darkSoftOcean;
        }
        return Colors.white24;
      }),
    ),
  );
}
