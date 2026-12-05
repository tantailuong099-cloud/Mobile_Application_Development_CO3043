import 'package:flutter/material.dart';

/// Motion tokens for durations and curves per DESIGN.MD v2.
class MotionTokens {
  MotionTokens._();

  // Durations
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration page = Duration(milliseconds: 450);
  static const Duration moment = Duration(milliseconds: 1400);
  static const Duration stagger = Duration(milliseconds: 60);

  static const Duration neonCard = Duration(seconds: 4);
  static const Duration neonCta = Duration(seconds: 2);
  static const Duration neonSheet = Duration(seconds: 6);

  // Curves
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubic;
  static const Curve bounce = Curves.elasticOut;
  static const Curve linear = Curves.linear;
}
