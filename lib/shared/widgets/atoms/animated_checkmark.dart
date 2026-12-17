import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion.dart';

/// Atom: success checkmark that draws itself in — circle sweep, then
/// the tick — the visual "done!" for a saved weigh-in or a reached
/// habit goal. Static (fully drawn) when motion is off.
class AnimatedCheckmark extends StatefulWidget {
  const AnimatedCheckmark({
    super.key,
    this.size = 64,
    this.color,
    this.showCircle = true,
  });

  final double size;

  /// Defaults to the theme primary color.
  final Color? color;

  /// Small habit-goal checks skip the surrounding circle.
  final bool showCircle;

  @override
  State<AnimatedCheckmark> createState() => _AnimatedCheckmarkState();
}

class _AnimatedCheckmarkState extends State<AnimatedCheckmark>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: DesignTokens.motionSlow,
        // Motion off → start already drawn, no animation.
        value: Motion.enabled(context) ? 0 : 1,
      );
      if (Motion.enabled(context)) _controller!.forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller!,
        builder: (context, _) => CustomPaint(
          painter: _CheckmarkPainter(
            progress: DesignTokens.motionEmphasized
                .transform(_controller!.value),
            color: color,
            showCircle: widget.showCircle,
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter({
    required this.progress,
    required this.color,
    required this.showCircle,
  });

  /// 0–1 eased progress.
  final double progress;
  final Color color;
  final bool showCircle;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.075;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (showCircle) {
      // Circle sweeps in over the first 55% of the timeline.
      final circleProgress = (progress / 0.55).clamp(0.0, 1.0);
      if (circleProgress > 0) {
        final rect = Offset.zero & size;
        canvas.drawArc(
          rect.deflate(strokeWidth),
          -math.pi / 2,
          math.pi * 2 * circleProgress,
          false,
          paint,
        );
      }
    }

    // Tick draws over the remaining timeline (or all of it when
    // there is no circle).
    final tickStart = showCircle ? 0.4 : 0.0;
    final tickProgress =
        ((progress - tickStart) / (1 - tickStart)).clamp(0.0, 1.0);
    if (tickProgress <= 0) return;

    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.30, h * 0.52)
      ..lineTo(w * 0.45, h * 0.67)
      ..lineTo(w * 0.72, h * 0.36);
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * tickProgress),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      showCircle != oldDelegate.showCircle;
}
