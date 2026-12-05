import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/neon_tokens.dart';

/// Animated (or static) cyberpunk neon gradient border with outer glow.
///
/// Uses [CustomPainter] + [SweepGradient] + [RepaintBoundary] so only the
/// border/glow layer repaints without rebuilding [child].
class NeonBorder extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  final double borderWidth;
  final double radius;
  final Duration duration;
  final double glowBlur;
  final double glowOpacity;
  final bool animate;
  final Color? fillColor;
  final EdgeInsets padding;

  const NeonBorder({
    super.key,
    required this.child,
    this.colors = NeonTokens.gradient,
    this.borderWidth = NeonTokens.borderWidth,
    this.radius = NeonTokens.radiusCard,
    this.duration = NeonTokens.durationCard,
    this.glowBlur = NeonTokens.glowBlur,
    this.glowOpacity = NeonTokens.glowOpacity,
    this.animate = true,
    this.fillColor,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<NeonBorder> createState() => _NeonBorderState();
}

class _NeonBorderState extends State<NeonBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant NeonBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
      if (_controller.isAnimating) {
        _controller.repeat();
      }
    }
    if (oldWidget.animate != widget.animate) {
      _syncAnimationState();
    }
  }

  void _syncAnimationState() {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final shouldAnimate = widget.animate && !disableAnimations;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final innerRadius = math.max(0.0, widget.radius - widget.borderWidth);
    final effectiveFill = widget.fillColor ?? NeonTokens.surface;

    return RepaintBoundary(
      child: CustomPaint(
        painter: _NeonBorderPainter(
          animation: _controller,
          colors: widget.colors,
          borderWidth: widget.borderWidth,
          radius: widget.radius,
          glowBlur: widget.glowBlur,
          glowOpacity: widget.glowOpacity,
          fillColor: effectiveFill,
        ),
        child: Padding(
          padding: EdgeInsets.all(widget.borderWidth),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(innerRadius),
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _NeonBorderPainter extends CustomPainter {
  final Animation<double> animation;
  final List<Color> colors;
  final double borderWidth;
  final double radius;
  final double glowBlur;
  final double glowOpacity;
  final Color fillColor;

  _NeonBorderPainter({
    required this.animation,
    required this.colors,
    required this.borderWidth,
    required this.radius,
    required this.glowBlur,
    required this.glowOpacity,
    required this.fillColor,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Offset.zero & size;
    final halfStroke = borderWidth / 2;
    final strokeRect = rect.deflate(halfStroke);
    final strokeRRect = RRect.fromRectAndRadius(
      strokeRect,
      Radius.circular(math.max(0.0, radius - halfStroke)),
    );

    final sweepGradient = SweepGradient(
      colors: colors,
      transform: GradientRotation(animation.value * 2 * math.pi),
    );
    final shader = sweepGradient.createShader(rect);

    // 1. Glow layer behind the main border
    if (glowBlur > 0 && glowOpacity > 0) {
      final glowPaint = Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowBlur)
        ..color = Colors.white.withValues(alpha: glowOpacity.clamp(0.0, 1.0));
      canvas.drawRRect(strokeRRect, glowPaint);
    }

    // 2. Solid interior fill (never gradient)
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(strokeRRect, fillPaint);

    // 3. Sharp neon border stroke on top
    final borderPaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawRRect(strokeRRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NeonBorderPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.radius != radius ||
        oldDelegate.glowBlur != glowBlur ||
        oldDelegate.glowOpacity != glowOpacity ||
        oldDelegate.fillColor != fillColor;
  }
}
