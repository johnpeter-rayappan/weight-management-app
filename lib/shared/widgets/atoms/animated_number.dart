import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion.dart';

/// Atom: a number that counts smoothly to its new value whenever it
/// changes (current weight, streak, change values) — the small
/// "it's moving!" reward that makes logging feel alive.
///
/// First build shows the value directly (no count from zero, which
/// reads as a glitch for body weight); later changes tween from the
/// previously displayed value. Collapses to instant when motion is
/// off (reduced-motion or the Animations setting).
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = DesignTokens.motionCountUp,
  });

  final double value;

  /// Formats the in-between values, e.g. UnitConverter.formatWeight.
  final String Function(double value) format;

  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      // begin == end on first build (no count-in); on rebuilds the
      // builder retargets from the currently displayed value.
      tween: Tween<double>(begin: value, end: value),
      duration: Motion.duration(context, duration),
      curve: DesignTokens.motionEmphasized,
      builder: (context, animated, _) =>
          Text(format(animated), style: style),
    );
  }
}
