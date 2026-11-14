import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF0B0B0C);
  static const Color card = Color(0xFF1E1E20);
  static const Color cardBorder = Color(0xFF38383B);
  static const Color primary = Color(0xFFFFC83D); // Warm Yellow
  static const Color coral = Color(0xFFFF6B6B); // Coral Red
  static const Color blue = Color(0xFF6BCBFF);
  static const Color green = Color(0xFF7EE08F);
  static const Color purple = Color(0xFFC78BFF);
  static const Color inputBg = Color(0xFF2A2A2C);
  static const Color inputBorder = Color(0xFF7A7A80);
  static const Color buttonDarkText = Color(0xFF121212);
  static const Color text = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFD8D8DC);
  static const Color textError = Color(0xFFFF9C85);
  static const Color bannerBg = Color(0xFF2E2A1E);
}

class AppTheme {
  // Direct color accessors
  static const Color backgroundColor = AppColors.background;
  static const Color cardColor = AppColors.card;
  static const Color borderColor = AppColors.cardBorder;
  static const Color primaryColor = AppColors.primary;
  static const Color coralColor = AppColors.coral;
  static const Color successColor = AppColors.green;
  static const Color surfaceColor = AppColors.card;
  static const Color textPrimary = AppColors.text;
  static const Color textSecondary = AppColors.textMuted;

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      cardColor: AppColors.card,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.coral,
        surface: AppColors.card,
        error: AppColors.coral,
      ),
      fontFamily: null, // System sans-serif
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF121212),
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.primary),
        titleTextStyle: TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1C1C1E),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.coral, width: 1.5),
        ),
        hintStyle: const TextStyle(color: Color(0xFF8E8E93)),
        labelStyle: const TextStyle(color: AppColors.textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.buttonDarkText,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.inputBg,
          foregroundColor: AppColors.text,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: AppColors.cardBorder, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
