import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Atom: hand-rolled confetti burst (no third-party package).
///
/// Particles launch upward/outward from the centre of the box, arc
/// under gravity, tumble, and fade out — transform/opacity only, so
/// it stays at 60fps on modest phones. Non-blocking by design:
/// wrapped in [IgnorePointer], it never intercepts taps, so the core
/// logging flow is never delayed. Colors come from the caller
/// (theme roles), never hard-coded here.
///
/// The caller decides whether confetti may render at all — when
/// motion is off (reduced-motion / Animations setting) this widget
/// is simply not inserted into the tree.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({
    super.key,
    required this.colors,
    this.big = false,
    this.onComplete,
  });

  /// Theme colors to tint the particles (primary/secondary/tertiary…).
  final List<Color> colors;

  /// Bigger, longer burst for badge unlocks / goal reached.
  final bool big;

  final VoidCallback? onComplete;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  Duration get _duration =>
      Duration(milliseconds: widget.big ? 1800 : 1200);

  @override
  void initState() {
    super.initState();
    // Fixed seed: the burst looks identical every time, which keeps
    // it tasteful (and tests deterministic).
    final random = math.Random(7);
    final count = widget.big ? 84 : 40;
    _particles = List.generate(count, (i) {
      // Launch cone: mostly upward, spread ±65° from vertical.
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * 2.27;
      final speed = (widget.big ? 340.0 : 270.0) *
          (0.55 + random.nextDouble() * 0.7);
      return _Particle(
        velocity: Offset(math.cos(angle) * speed, math.sin(angle) * speed),
        size: 5 + random.nextDouble() * 4.5,
        colorIndex: i % widget.colors.length,
        isCircle: random.nextBool(),
        rotation: random.nextDouble() * math.pi,
        rotationSpeed: (random.nextDouble() - 0.5) * 14,
        drift: (random.nextDouble() - 0.5) * 40,
      );
    });
    _controller = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onComplete?.call();
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(
            particles: _particles,
            colors: widget.colors,
            elapsedSeconds:
                _controller.value * _duration.inMilliseconds / 1000,
            progress: _controller.value,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.velocity,
    required this.size,
    required this.colorIndex,
    required this.isCircle,
    required this.rotation,
    required this.rotationSpeed,
    required this.drift,
  });

  /// Initial velocity in dp/second.
  final Offset velocity;
  final double size;
  final int colorIndex;
  final bool isCircle;
  final double rotation;
  final double rotationSpeed;

  /// Gentle sideways sway while falling (dp/second).
  final double drift;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.particles,
    required this.colors,
    required this.elapsedSeconds,
    required this.progress,
  });

  final List<_Particle> particles;
  final List<Color> colors;
  final double elapsedSeconds;
  final double progress;

  static const double _gravity = 620; // dp/s² — floaty, paper-like.

  @override
  void paint(Canvas canvas, Size size) {
    // Burst origin: centre of the box, slightly above middle so the
    // arc has room to fall.
    final origin = Offset(size.width / 2, size.height * 0.42);
    // Fade out over the last 35% of the burst.
    final opacity = progress < 0.65
        ? 1.0
        : (1 - (progress - 0.65) / 0.35).clamp(0.0, 1.0);
    if (opacity <= 0) return;

    final t = elapsedSeconds;
    for (final particle in particles) {
      final position = Offset(
        origin.dx +
            particle.velocity.dx * t +
            particle.drift * t * t,
        origin.dy +
            particle.velocity.dy * t +
            0.5 * _gravity * t * t,
      );
      final paint = Paint()
        ..color = colors[particle.colorIndex].withValues(alpha: opacity);
      if (particle.isCircle) {
        canvas.drawCircle(position, particle.size / 2, paint);
      } else {
        canvas.save();
        canvas.translate(position.dx, position.dy);
        canvas.rotate(particle.rotation + particle.rotationSpeed * t);
        // Squash height by |cos| to fake paper flutter.
        final flutter =
            (math.cos(particle.rotationSpeed * t)).abs() * 0.7 + 0.3;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.size,
            height: particle.size * 0.62 * flutter,
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      progress != oldDelegate.progress || colors != oldDelegate.colors;
}
