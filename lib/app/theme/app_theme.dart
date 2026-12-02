import 'package:flutter/material.dart';

class AppColors {
  // Report Table 16 palette: near-black background (#0B0B0C), dark cards (#1E1E20)
  static const Color background = Color(0xFF0B0B0C);
  // Card and surface layers with clear tonal separation
  static const Color card = Color(0xFF1E1E20);
  static const Color surface = Color(0xFF26272B);
  static const Color surfaceHighlight = Color(0xFF303238);
  static const Color cardBorder = Color(0xFF32343B);
  static const Color cardBorderSubtle = Color(0x1FFFFFFF);

  // Accent & Brand Colors
  static const Color primary = Color(0xFFFFC83D); // Warm Golden Yellow
  static const Color primaryGlow = Color(0x33FFC83D);
  static const Color coral = Color(0xFFFF6B6B); // Report Table 16 Coral (#FF6B6B)
  static const Color blue = Color(0xFF5CAEFF);
  static const Color green = Color(0xFF34D399); // Mint Emerald
  static const Color purple = Color(0xFFB37BFF);

  // Inputs & Controls
  static const Color inputBg = Color(0xFF26272B);
  static const Color inputBorder = Color(0xFF3E404A);
  static const Color buttonDarkText = Color(0xFF0B0B0C);

  // Typography Tokens (WCAG 2.2 AA >= 4.5:1 on #0B0B0C and #1E1E20; off-white avoids 21:1 glare)
  static const Color text = Color(0xFFEAEAEF);
  static const Color textMuted = Color(0xFFB0B3C0);
  static const Color textSubtle = Color(0xFF9498A6);
  static const Color textError = Color(0xFFFF6B6B);
}

class AppTheme {
  // Direct color accessors
  static const Color backgroundColor = AppColors.background;
  static const Color cardColor = AppColors.card;
  static const Color surfaceColor = AppColors.surface;
  static const Color borderColor = AppColors.cardBorder;
  static const Color primaryColor = AppColors.primary;
  static const Color coralColor = AppColors.coral;
  static const Color successColor = AppColors.green;
  static const Color textPrimary = AppColors.text;
  static const Color textSecondary = AppColors.textMuted;

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      cardColor: AppColors.card,
      splashFactory: InkRipple.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: AppColors.primary.withOpacity(0.08),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.coral,
        surface: AppColors.card,
        error: AppColors.coral,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.text),
        titleTextStyle: TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.inputBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.inputBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.coral, width: 1.2),
        ),
        hintStyle: const TextStyle(color: AppColors.textSubtle, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.buttonDarkText,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.text,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          side: const BorderSide(color: AppColors.cardBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surface,
        contentTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStateProperty.all(const Size.fromHeight(48)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primary;
            }
            return AppColors.card;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.buttonDarkText;
            }
            return AppColors.textMuted;
          }),
          side: WidgetStateProperty.all(
            const BorderSide(color: AppColors.cardBorder),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          textStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
