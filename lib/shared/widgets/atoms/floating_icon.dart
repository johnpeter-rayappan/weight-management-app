import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion.dart';

/// Atom: empty-state illustration — the icon gently floats above a
/// soft pulsing halo, so a screen with no data yet still feels
/// alive and inviting instead of broken. Transform/opacity only.
/// Completely static (controller stopped, no frames) when motion
/// is off.
///
/// Note: this is the one intentionally looping animation in the
/// app; it only exists on empty states (log/insights with no data).
class FloatingIcon extends StatefulWidget {
  const FloatingIcon({super.key, required this.icon});

  final IconData icon;

  @override
  State<FloatingIcon> createState() => _FloatingIconState();
}

class _FloatingIconState extends State<FloatingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignTokens.motionFloat,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Start/stop with the motion gate so turning animations off
    // (setting or platform) truly stops the loop.
    if (Motion.enabled(context)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else if (_controller.isAnimating) {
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
    final theme = Theme.of(context);
    final motionOn = Motion.enabled(context);
    final haloSize = DesignTokens.iconXl * 2.1;
    return ExcludeSemantics(
      child: SizedBox(
        width: haloSize,
        height: haloSize,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            // Sine ease for a weightless bob; halo breathes in
            // counter-phase (bigger + fainter as the icon rises).
            final t = motionOn
                ? (math.sin(_controller.value * math.pi * 2 - math.pi / 2) +
                        1) /
                    2
                : 0.5;
            final floatOffset = (t - 0.5) * 12;
            final haloScale = 1 + t * 0.08;
            final haloOpacity = 0.55 - t * 0.2;
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: haloScale,
                  child: Container(
                    width: haloSize,
                    height: haloSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primaryContainer
                          .withValues(alpha: haloOpacity),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, floatOffset),
                  child: Icon(
                    widget.icon,
                    size: DesignTokens.iconXl,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
