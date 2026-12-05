import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/motion_tokens.dart';

/// "Polaroid develop" reveal effect for newly captured or revealed photos:
/// transitions from blurred + desaturated to sharp + full color over [MotionTokens.moment].
/// Respects [MediaQueryData.disableAnimations].
class DevelopPhoto extends StatelessWidget {
  final Widget child;
  final bool enabled;

  const DevelopPhoto({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (!enabled || disableAnimations) {
      return child;
    }

    return child
        .animate()
        .blur(
          begin: const Offset(14, 14),
          end: Offset.zero,
          duration: MotionTokens.moment,
          curve: MotionTokens.standard,
        )
        .saturate(
          begin: 0,
          end: 1,
          duration: MotionTokens.moment,
          curve: MotionTokens.standard,
        )
        .fadeIn(
          duration: MotionTokens.normal,
          curve: MotionTokens.standard,
        );
  }
}
