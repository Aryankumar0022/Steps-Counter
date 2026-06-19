import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AnimatedProgressRing extends StatelessWidget {
  const AnimatedProgressRing({
    required this.progress,
    required this.child,
    super.key,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0, 1)),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox.square(
        dimension: 260,
        child: CustomPaint(
          painter: _RingPainter(
            progress: value,
            trackColor: colors.surfaceContainerHighest,
            gradientStart: isDark ? AppColors.ringStartDark : AppColors.ringStart,
            gradientEnd: isDark ? AppColors.ringEndDark : AppColors.ringEnd,
            glowColor: isDark ? AppColors.ringGlowDark : AppColors.ringGlow,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.gradientStart,
    required this.gradientEnd,
    required this.glowColor,
  });

  final double progress;
  final Color trackColor;
  final Color gradientStart;
  final Color gradientEnd;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 18.0;
    final bounds = Offset.zero & size;
    final arcBounds = bounds.deflate(strokeWidth / 2);
    const startAngle = -math.pi / 2;
    final sweepAngle = math.pi * 2 * progress;

    // Track
    final track = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(arcBounds, startAngle, math.pi * 2, false, track);

    if (progress <= 0) return;

    // Glow layer
    final glow = Paint()
      ..strokeWidth = strokeWidth + 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
      ..shader = ui.Gradient.sweep(
        bounds.center,
        [gradientStart, gradientEnd],
        [0, 1],
        TileMode.clamp,
        startAngle,
        startAngle + sweepAngle,
      );
    canvas.drawArc(arcBounds, startAngle, sweepAngle, false, glow);

    // Active gradient arc
    final active = Paint()
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..shader = ui.Gradient.sweep(
        bounds.center,
        [gradientStart, gradientEnd],
        [0, 1],
        TileMode.clamp,
        startAngle,
        startAngle + sweepAngle,
      );
    canvas.drawArc(arcBounds, startAngle, sweepAngle, false, active);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.gradientStart != gradientStart ||
      oldDelegate.gradientEnd != gradientEnd;
}
