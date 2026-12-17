import 'package:flutter/material.dart';

import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';
import 'animated_number.dart';

/// Atom: circular progress ring with a centred label (goal progress).
/// Animates between values (instant under reduced-motion) and
/// exposes the percentage as a semantics value.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.fraction,
    required this.centerLabel,
    this.caption,
    this.size = 120,
  });

  /// 0.0–1.0 (values above 1 are clamped visually).
  final double fraction;
  final String centerLabel;
  final String? caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = fraction.clamp(0.0, 1.0);
    return Semantics(
      label: caption,
      value: centerLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            // Sweeps up from empty on first load, then tweens
            // between values on change (instant when motion off).
            tween: Tween(begin: 0, end: clamped),
            duration:
                Breakpoints.motion(context, DesignTokens.motionCountUp),
            curve: DesignTokens.motionEmphasized,
            builder: (context, animated, _) => Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: animated,
                  strokeWidth: 10,
                  backgroundColor:
                      theme.colorScheme.surfaceContainerHighest,
                  color: theme.colorScheme.primary,
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(DesignTokens.spaceSm),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Percentage counts up with the sweep when
                          // the label is a plain percent.
                          if (centerLabel.endsWith('%'))
                            AnimatedNumber(
                              value: clamped * 100,
                              format: (v) => '${v.round()}%',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          else
                            Text(
                              centerLabel,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (caption != null)
                            Text(
                              caption!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
