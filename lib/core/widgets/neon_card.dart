import 'package:flutter/material.dart';
import '../theme/neon_tokens.dart';
import 'neon_border.dart';

/// Card wrapped in a [NeonBorder] (4s loop, radius 20 by default).
///
/// For long scrollable lists, pass `animate: false` or only animate focused
/// items to keep frame times smooth.
class NeonCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool animate;
  final List<Color> colors;
  final double glowOpacity;
  final Color? fillColor;
  final VoidCallback? onTap;

  const NeonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(NeonTokens.space16),
    this.animate = true,
    this.colors = NeonTokens.gradient,
    this.glowOpacity = NeonTokens.glowOpacity,
    this.fillColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = NeonBorder(
      colors: colors,
      borderWidth: NeonTokens.borderWidth,
      radius: NeonTokens.radiusCard,
      duration: NeonTokens.durationCard,
      glowBlur: NeonTokens.glowBlur,
      glowOpacity: glowOpacity,
      animate: animate,
      fillColor: fillColor ?? NeonTokens.surface,
      padding: padding,
      child: child,
    );

    if (onTap == null) return border;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NeonTokens.radiusCard),
      child: border,
    );
  }
}
