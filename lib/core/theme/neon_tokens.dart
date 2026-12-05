import 'package:flutter/material.dart';

/// Design tokens for the Dark Cyberpunk Neon Animated Border UI.
class NeonTokens {
  NeonTokens._();

  // Colors
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF0A0A0F);
  static const Color neonPink = Color(0xFFFF00E5);
  static const Color neonPurple = Color(0xFF7B2FFF);
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A0B0);
  static const Color borderIdle = Color(0xFF2A2A35);
  static const Color error = Color(0xFFFF3366);

  /// Closed-loop gradient for seamless rotation on borders.
  static const List<Color> gradient = [
    neonPink,
    neonPurple,
    neonCyan,
    neonPink,
  ];

  // Dimensions & Animation
  static const double borderWidth = 2.0;
  static const double radiusCard = 20.0;
  static const double radiusButton = 16.0;
  static const double glowBlur = 16.0;
  static const double glowOpacity = 0.5;
  static const double buttonGlowOpacity = 0.7;

  static const Duration durationCard = Duration(seconds: 4);
  static const Duration durationButton = Duration(seconds: 2);
  static const Duration durationDialog = Duration(seconds: 6);

  // Spacing
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  // Typography weights
  static const FontWeight weightHeading = FontWeight.w700;
  static const FontWeight weightBody = FontWeight.w400;
  static const FontWeight weightMetric = FontWeight.w600;
}
