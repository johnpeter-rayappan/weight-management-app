import 'package:flutter/material.dart';

import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';
import 'animated_number.dart';
import 'pulse_on_change.dart';

/// Atom: a single headline statistic (label + big value + optional
/// caption). One merged semantics node announces "label: value,
/// caption" exactly once; the visual children are excluded from the
/// semantics tree to avoid double-reading. Text wraps instead of
/// truncating so 200% text scaling stays readable (WCAG 1.4.4).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.icon,
    this.valueColor,
    this.animatedValue,
    this.valueFormatter,
    this.pulseTrigger,
  });

  final String label;
  final String value;
  final String? caption;
  final IconData? icon;
  final Color? valueColor;

  /// When set (with [valueFormatter]), the value counts smoothly to
  /// its new number instead of cross-fading — e.g. current weight
  /// after a save. [value] remains the semantics/final string.
  final double? animatedValue;
  final String Function(double value)? valueFormatter;

  /// When this increases, the icon gives one celebratory pulse
  /// (e.g. the streak flame when today's log extends the streak).
  final int? pulseTrigger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value${caption != null ? ', $caption' : ''}',
      child: ExcludeSemantics(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (icon != null) ...[
                      PulseOnChange(
                        trigger: pulseTrigger ?? 0,
                        child: Icon(
                          icon,
                          size: DesignTokens.iconSm,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: DesignTokens.spaceXs),
                    ],
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spaceSm),
                // Animated value change (instant under reduced-motion):
                // numeric stats count to the new value, others fade.
                if (animatedValue != null && valueFormatter != null)
                  AnimatedNumber(
                    value: animatedValue!,
                    format: valueFormatter!,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: valueColor,
                    ),
                  )
                else
                  AnimatedSwitcher(
                  duration: Breakpoints.motion(
                    context,
                    DesignTokens.motionMedium,
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                  child: Text(
                    value,
                    key: ValueKey(value),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: valueColor,
                    ),
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: DesignTokens.spaceXs),
                  Text(
                    caption!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
