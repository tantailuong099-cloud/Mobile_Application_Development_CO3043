import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/motion_tokens.dart';
import '../theme/neon_tokens.dart';

/// Wrapper for the Rive-driven streak flame.
///
/// TODO(assets): Add `assets/rive/streak_flame.riv` with a state machine
/// accepting numeric input `level` (0..N), register it in `pubspec.yaml`,
/// and swap the placeholder below with `RiveAnimation.asset(...)`.
class StreakFlame extends StatelessWidget {
  final int streakDays;
  final double size;

  const StreakFlame({
    super.key,
    required this.streakDays,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final isActive = streakDays > 0;
    final color = isActive ? NeonTokens.neonPink : NeonTokens.textSecondary;

    final icon = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: NeonTokens.space12,
        vertical: NeonTokens.space8,
      ),
      decoration: BoxDecoration(
        color: NeonTokens.surface,
        borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
        border: Border.all(
          color: isActive ? NeonTokens.neonPink : NeonTokens.borderIdle,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: size * 0.78,
            color: color,
            shadows: isActive
                ? [
                    Shadow(
                      color: NeonTokens.neonPink.withValues(alpha: 0.7),
                      blurRadius: NeonTokens.glowBlur * 0.7,
                    ),
                  ]
                : null,
          ),
          const SizedBox(width: NeonTokens.space4),
          Text(
            '$streakDays',
            style: TextStyle(
              fontSize: 14,
              fontWeight: NeonTokens.weightMetric,
              color: isActive ? NeonTokens.textPrimary : NeonTokens.textSecondary,
            ),
          ),
        ],
      ),
    );

    if (!isActive || disableAnimations) return icon;

    return icon
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 0.97,
          end: 1.04,
          duration: MotionTokens.neonCta,
          curve: MotionTokens.standard,
        );
  }
}
