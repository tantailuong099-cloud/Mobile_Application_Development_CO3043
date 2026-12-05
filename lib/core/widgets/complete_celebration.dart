import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/motion_tokens.dart';
import '../theme/neon_tokens.dart';

/// Challenge completion celebration: neon green tick + neon confetti + heavy haptic.
///
/// TODO(assets): Optionally replace the custom-painted tick with a one-shot
/// `Lottie.asset('assets/lottie/success_tick.json', repeat: false, errorBuilder: ...)`
/// once the Lottie file is added.
class CompleteCelebration extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onDone;

  const CompleteCelebration({
    super.key,
    this.title = 'Challenge Complete!',
    this.subtitle = 'Your crew\'s snaps are now unlocked.',
    this.onDone,
  });

  static Future<void> show(
    BuildContext context, {
    String title = 'Challenge Complete!',
    String subtitle = 'Your crew\'s snaps are now unlocked.',
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CompleteCelebration(
        title: title,
        subtitle: subtitle,
        onDone: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  State<CompleteCelebration> createState() => _CompleteCelebrationState();
}

class _CompleteCelebrationState extends State<CompleteCelebration> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: MotionTokens.moment);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final disableAnimations =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      HapticFeedback.heavyImpact();
      if (!disableAnimations) {
        _confettiController.play();
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final tickBadge = Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: NeonTokens.surface,
        shape: BoxShape.circle,
        border: Border.all(color: NeonTokens.neonGreen, width: NeonTokens.borderWidth),
        boxShadow: [
          BoxShadow(
            color: NeonTokens.neonGreen.withValues(alpha: NeonTokens.glowOpacity),
            blurRadius: NeonTokens.glowBlur,
          ),
        ],
      ),
      child: const CustomPaint(
        painter: _NeonTickPainter(),
      ),
    );

    return Dialog(
      backgroundColor: NeonTokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NeonTokens.radiusCard),
        side: const BorderSide(
          color: NeonTokens.neonGreen,
          width: NeonTokens.borderWidth,
        ),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          if (!disableAnimations)
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: -math.pi / 2,
              emissionFrequency: 0.06,
              numberOfParticles: 18,
              maxBlastForce: 18,
              minBlastForce: 8,
              gravity: 0.25,
              colors: const [
                NeonTokens.neonPink,
                NeonTokens.neonPurple,
                NeonTokens.neonCyan,
                NeonTokens.neonGreen,
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(NeonTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (disableAnimations)
                  tickBadge
                else
                  tickBadge
                      .animate()
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        end: const Offset(1.0, 1.0),
                        duration: MotionTokens.page,
                        curve: MotionTokens.bounce,
                      )
                      .fadeIn(duration: MotionTokens.fast),
                const SizedBox(height: NeonTokens.space16),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: NeonTokens.weightHeading,
                    color: NeonTokens.textPrimary,
                  ),
                ),
                const SizedBox(height: NeonTokens.space8),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: NeonTokens.weightBody,
                    color: NeonTokens.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: NeonTokens.space24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.onDone ?? () => Navigator.of(context).pop(),
                    child: const Text('View Crew Snaps'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonTickPainter extends CustomPainter {
  const _NeonTickPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.74, size.height * 0.35);

    final glowPaint = Paint()
      ..color = NeonTokens.neonGreen.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final paint = Paint()
      ..color = NeonTokens.neonGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
