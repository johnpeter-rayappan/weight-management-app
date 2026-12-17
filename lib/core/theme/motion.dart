import 'package:flutter/widgets.dart';

/// Motion gate: the single place that decides whether expressive
/// animation may run.
///
/// Animation is OFF when either:
/// - the platform reduced-motion accessibility setting is on
///   ([MediaQuery.disableAnimationsOf], WCAG 2.3.3), or
/// - the user turned off the in-app Animations setting
///   (Settings → Animations, persisted in local settings).
///
/// When off, every animation in the app collapses to instant or a
/// plain fade — celebrations still show their message, numbers jump
/// straight to their value, confetti never renders. The core flow
/// (logging a weight) is never delayed by animation either way.
class MotionScope extends InheritedWidget {
  const MotionScope({
    super.key,
    required this.animationsEnabled,
    required super.child,
  });

  /// The in-app Animations setting (default on).
  final bool animationsEnabled;

  static MotionScope? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionScope>();

  @override
  bool updateShouldNotify(MotionScope oldWidget) =>
      animationsEnabled != oldWidget.animationsEnabled;
}

/// Helpers every animated widget uses instead of reading MediaQuery
/// or settings directly.
abstract final class Motion {
  /// True when expressive animation may run in this context.
  /// Defaults to enabled when no [MotionScope] is present (partial
  /// widget trees in tests), but platform reduced-motion always wins.
  static bool enabled(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return false;
    return MotionScope._of(context)?.animationsEnabled ?? true;
  }

  /// [duration] when animation is enabled, [Duration.zero] otherwise —
  /// so implicit animations (TweenAnimationBuilder, AnimatedSwitcher,
  /// fl_chart) land instantly instead of being removed.
  static Duration duration(BuildContext context, Duration duration) =>
      enabled(context) ? duration : Duration.zero;
}
