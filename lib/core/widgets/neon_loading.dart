import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/neon_tokens.dart';

/// Rotating circular neon loading indicator using [SweepGradient].
class NeonLoading extends StatefulWidget {
  final double size;
  final double strokeWidth;
  final List<Color> colors;

  const NeonLoading({
    super.key,
    this.size = 36,
    this.strokeWidth = 3.0,
    this.colors = NeonTokens.gradient,
  });

  @override
  State<NeonLoading> createState() => _NeonLoadingState();
}

class _NeonLoadingState extends State<NeonLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: NeonTokens.durationButton,
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations && _controller.isAnimating) {
      _controller.stop();
    } else if (!disableAnimations && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _NeonLoadingPainter(
            animation: _controller,
            strokeWidth: widget.strokeWidth,
            colors: widget.colors,
          ),
        ),
      ),
    );
  }
}

class _NeonLoadingPainter extends CustomPainter {
  final Animation<double> animation;
  final double strokeWidth;
  final List<Color> colors;

  _NeonLoadingPainter({
    required this.animation,
    required this.strokeWidth,
    required this.colors,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final sweep = SweepGradient(
      colors: colors,
      transform: GradientRotation(animation.value * 2 * math.pi),
    );
    final shader = sweep.createShader(rect);

    final glowPaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final strokePaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCircle(
      center: rect.center,
      radius: radius,
    );
    const startAngle = 0.0;
    const sweepAngle = math.pi * 1.5;

    canvas.drawArc(arcRect, startAngle, sweepAngle, false, glowPaint);
    canvas.drawArc(arcRect, startAngle, sweepAngle, false, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _NeonLoadingPainter oldDelegate) {
    return oldDelegate.strokeWidth != strokeWidth || oldDelegate.colors != colors;
  }
}
