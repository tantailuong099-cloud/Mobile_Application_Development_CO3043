import 'package:flutter/material.dart';
import 'neon_tokens.dart';

/// Backward-compatible color aliases mapped to [NeonTokens].
class AppColors {
  static const Color background = NeonTokens.background;
  static const Color card = NeonTokens.surface;
  static const Color surface = NeonTokens.surface;
  static const Color surfaceHighlight = Color(0xFF14141F);
  static const Color cardBorder = NeonTokens.borderIdle;
  static const Color cardBorderSubtle = NeonTokens.borderIdle;

  static const Color primary = NeonTokens.neonCyan;
  static const Color primaryGlow = Color(0x3300F0FF);
  static const Color coral = NeonTokens.error;
  static const Color blue = NeonTokens.neonCyan;
  static const Color green = NeonTokens.neonGreen;
  static const Color purple = NeonTokens.neonPurple;
  static const Color pink = NeonTokens.neonPink;

  static const Color inputBg = NeonTokens.surface;
  static const Color inputBorder = NeonTokens.borderIdle;
  static const Color buttonDarkText = NeonTokens.textPrimary;

  static const Color text = NeonTokens.textPrimary;
  static const Color textMuted = NeonTokens.textSecondary;
  static const Color textSubtle = NeonTokens.textSecondary;
  static const Color textError = NeonTokens.error;
}

class AppTheme {
  static const Color backgroundColor = NeonTokens.background;
  static const Color cardColor = NeonTokens.surface;
  static const Color surfaceColor = NeonTokens.surface;
  static const Color borderColor = NeonTokens.borderIdle;
  static const Color primaryColor = NeonTokens.neonCyan;
  static const Color coralColor = NeonTokens.error;
  static const Color successColor = NeonTokens.neonGreen;
  static const Color textPrimary = NeonTokens.textPrimary;
  static const Color textSecondary = NeonTokens.textSecondary;

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NeonTokens.background,
      cardColor: NeonTokens.surface,
      splashFactory: InkRipple.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: NeonTokens.neonCyan.withValues(alpha: 0.10),
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        primary: NeonTokens.neonCyan,
        secondary: NeonTokens.neonPink,
        tertiary: NeonTokens.neonPurple,
        surface: NeonTokens.surface,
        error: NeonTokens.error,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: NeonTokens.textPrimary,
          fontWeight: NeonTokens.weightHeading,
        ),
        headlineMedium: TextStyle(
          color: NeonTokens.textPrimary,
          fontWeight: NeonTokens.weightHeading,
        ),
        titleLarge: TextStyle(
          color: NeonTokens.textPrimary,
          fontWeight: NeonTokens.weightHeading,
        ),
        titleMedium: TextStyle(
          color: NeonTokens.textPrimary,
          fontWeight: NeonTokens.weightHeading,
        ),
        bodyLarge: TextStyle(
          color: NeonTokens.textPrimary,
          fontWeight: NeonTokens.weightBody,
        ),
        bodyMedium: TextStyle(
          color: NeonTokens.textSecondary,
          fontWeight: NeonTokens.weightBody,
        ),
        labelLarge: TextStyle(
          color: NeonTokens.textPrimary,
          fontWeight: NeonTokens.weightMetric,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: NeonTokens.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: NeonTokens.textPrimary),
        titleTextStyle: TextStyle(
          color: NeonTokens.textPrimary,
          fontSize: 18,
          fontWeight: NeonTokens.weightHeading,
          letterSpacing: -0.3,
        ),
        shape: Border(
          bottom: BorderSide(color: NeonTokens.borderIdle, width: 1.0),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: NeonTokens.background,
        selectedItemColor: NeonTokens.neonCyan,
        unselectedItemColor: NeonTokens.textSecondary,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NeonTokens.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NeonTokens.space16,
          vertical: NeonTokens.space16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          borderSide: const BorderSide(color: NeonTokens.borderIdle, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          borderSide: const BorderSide(color: NeonTokens.borderIdle, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          borderSide: const BorderSide(
            color: NeonTokens.neonCyan,
            width: NeonTokens.borderWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          borderSide: const BorderSide(
            color: NeonTokens.error,
            width: NeonTokens.borderWidth,
          ),
        ),
        hintStyle: const TextStyle(
          color: NeonTokens.textSecondary,
          fontSize: 14,
          fontWeight: NeonTokens.weightBody,
        ),
        labelStyle: const TextStyle(
          color: NeonTokens.textSecondary,
          fontSize: 14,
          fontWeight: NeonTokens.weightBody,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NeonTokens.surface,
          foregroundColor: NeonTokens.textPrimary,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          side: const BorderSide(
            color: NeonTokens.neonCyan,
            width: NeonTokens.borderWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: NeonTokens.weightHeading,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: NeonTokens.surface,
          foregroundColor: NeonTokens.textPrimary,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          side: const BorderSide(color: NeonTokens.borderIdle, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: NeonTokens.weightMetric,
            letterSpacing: -0.2,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NeonTokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NeonTokens.radiusCard),
          side: const BorderSide(color: NeonTokens.borderIdle),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: NeonTokens.surface,
        contentTextStyle: const TextStyle(
          color: NeonTokens.textPrimary,
          fontSize: 14,
          fontWeight: NeonTokens.weightBody,
        ),
        actionTextColor: NeonTokens.neonCyan,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          side: const BorderSide(color: NeonTokens.borderIdle),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStateProperty.all(const Size.fromHeight(48)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return NeonTokens.surface;
            }
            return NeonTokens.background;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return NeonTokens.neonCyan;
            }
            return NeonTokens.textSecondary;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const BorderSide(
                color: NeonTokens.neonCyan,
                width: NeonTokens.borderWidth,
              );
            }
            return const BorderSide(color: NeonTokens.borderIdle);
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
            ),
          ),
          textStyle: WidgetStateProperty.all(
            const TextStyle(
              fontSize: 14,
              fontWeight: NeonTokens.weightHeading,
            ),
          ),
        ),
      ),
    );
  }
}
