import 'package:flutter/material.dart';
import '../theme/neon_tokens.dart';
import 'neon_border.dart';
import 'neon_loading.dart';

/// Primary CTA or Secondary button following the Dark Neon UI rules:
/// - Primary (`isPrimary: true`): [NeonBorder] 2s/loop, `glowOpacity` 0.7, bold white text.
/// - Secondary (`isPrimary: false`): static [NeonTokens.borderIdle] border, no glow, no animate.
class NeonButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isLoading;
  final IconData? icon;
  final bool animate;

  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isPrimary = true,
    this.isLoading = false,
    this.icon,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    final content = SizedBox(
      height: 52,
      child: Center(
        child: isLoading
            ? const NeonLoading(size: 22, strokeWidth: 2.5)
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 20,
                      color: isEnabled
                          ? NeonTokens.textPrimary
                          : NeonTokens.textSecondary,
                    ),
                    const SizedBox(width: NeonTokens.space8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isPrimary
                          ? NeonTokens.weightHeading
                          : NeonTokens.weightMetric,
                      color: isEnabled
                          ? NeonTokens.textPrimary
                          : NeonTokens.textSecondary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
      ),
    );

    if (!isPrimary) {
      return Material(
        color: NeonTokens.surface,
        borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
              border: Border.all(
                color: NeonTokens.borderIdle,
                width: NeonTokens.borderWidth,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: NeonTokens.space16),
            child: content,
          ),
        ),
      );
    }

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.55,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
        child: NeonBorder(
          borderWidth: NeonTokens.borderWidth,
          radius: NeonTokens.radiusButton,
          duration: NeonTokens.durationButton,
          glowBlur: NeonTokens.glowBlur,
          glowOpacity: isEnabled ? NeonTokens.buttonGlowOpacity : 0.0,
          animate: animate && isEnabled,
          fillColor: NeonTokens.surface,
          padding: const EdgeInsets.symmetric(horizontal: NeonTokens.space16),
          child: content,
        ),
      ),
    );
  }
}
