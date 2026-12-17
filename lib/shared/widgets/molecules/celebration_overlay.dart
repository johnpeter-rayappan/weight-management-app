import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion.dart';
import '../../../domain/entities/goal.dart';
import '../../../domain/entities/weight_entry.dart';
import '../../../domain/services/goal_service.dart';
import '../../../domain/services/motivation_service.dart';
import '../../../domain/services/streak_service.dart';
import '../../../l10n/app_localizations.dart';
import '../atoms/animated_checkmark.dart';
import '../atoms/confetti_burst.dart';

/// What to celebrate after a weigh-in is saved, computed from the
/// state before vs after the save:
/// - goal newly reached → big celebration,
/// - a badge newly unlocked → big celebration,
/// - streak extended → streak message,
/// - otherwise a rotating encouragement.
/// Pure function of the data, so it is easy to reason about and test.
({String message, bool big}) weightSavedCelebration({
  required AppLocalizations l10n,
  required List<WeightEntry> entriesBefore,
  required List<WeightEntry> entriesAfter,
  required Goal? goal,
}) {
  double? latestKg(List<WeightEntry> entries) =>
      entries.isEmpty ? null : entries.first.weightKg;

  final beforeKg = latestKg(entriesBefore);
  final afterKg = latestKg(entriesAfter);

  if (goal != null && afterKg != null) {
    final wasAchieved =
        beforeKg != null && GoalService.isAchieved(goal, beforeKg);
    if (!wasAchieved && GoalService.isAchieved(goal, afterKg)) {
      return (message: l10n.goalAchieved, big: true);
    }
  }

  final achievedBefore = MotivationService.badges(
    entries: entriesBefore,
    goal: goal,
    currentWeightKg: beforeKg,
  ).where((b) => b.achieved).map((b) => b.id).toSet();
  final newlyUnlocked = MotivationService.badges(
    entries: entriesAfter,
    goal: goal,
    currentWeightKg: afterKg,
  ).where((b) => b.achieved && !achievedBefore.contains(b.id)).toList();
  if (newlyUnlocked.isNotEmpty) {
    return (
      message: '${l10n.badgeUnlocked}: ${newlyUnlocked.first.title}',
      big: true,
    );
  }

  final streakBefore = StreakService.currentStreak(entriesBefore);
  final streakAfter = StreakService.currentStreak(entriesAfter);
  if (streakAfter > streakBefore && streakAfter >= 2) {
    return (message: l10n.streakExtended(streakAfter), big: false);
  }

  final encouragements = [
    l10n.encourage1,
    l10n.encourage2,
    l10n.encourage3,
    l10n.encourage4,
  ];
  return (
    message: encouragements[entriesAfter.length % encouragements.length],
    big: false,
  );
}

/// Molecule: the weight-saved celebration — animated checkmark,
/// theme-colored confetti burst, and an encouraging message that
/// slides/fades in, then dismisses itself.
///
/// Non-blocking by design: the whole overlay is [IgnorePointer], so
/// the user can keep typing/tapping/scrolling underneath; logging
/// is never delayed. When motion is off (reduced-motion or the
/// Animations setting) there is no confetti and no slide — just a
/// static check and the message fading in/out. The message is a
/// semantics live region so screen readers announce it.
abstract final class CelebrationOverlay {
  static void show(
    BuildContext context, {
    required String message,
    bool big = false,
  }) {
    HapticFeedback.lightImpact();
    final overlay = Overlay.of(context, rootOverlay: true);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _CelebrationView(
        message: message,
        big: big,
        onDone: entry.remove,
      ),
    );
    overlay.insert(entry);
  }
}

class _CelebrationView extends StatefulWidget {
  const _CelebrationView({
    required this.message,
    required this.big,
    required this.onDone,
  });

  final String message;
  final bool big;
  final VoidCallback onDone;

  @override
  State<_CelebrationView> createState() => _CelebrationViewState();
}

class _CelebrationViewState extends State<_CelebrationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Frame-driven lifetime (no timers): the entry removes itself
    // when the controller completes.
    _controller = AnimationController(
      vsync: this,
      duration: widget.big
          ? DesignTokens.motionCelebrationBig
          : DesignTokens.motionCelebration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onDone();
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final motionOn = Motion.enabled(context);

    return IgnorePointer(
      child: Stack(
        children: [
          if (motionOn)
            Positioned.fill(
              child: ConfettiBurst(
                big: widget.big,
                colors: [
                  scheme.primary,
                  scheme.secondary,
                  scheme.tertiary,
                  DesignTokens.accent,
                ],
              ),
            ),
          Positioned.fill(
            child: Align(
              // Slightly above centre on phones: clear of the
              // keyboard and bottom navigation.
              alignment: const Alignment(0, -0.25),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = _controller.value;
                  // In over the first 18%, hold, out over the last 20%.
                  final fadeIn = (t / 0.18).clamp(0.0, 1.0);
                  final fadeOut = t < 0.8
                      ? 1.0
                      : (1 - (t - 0.8) / 0.2).clamp(0.0, 1.0);
                  final easedIn =
                      DesignTokens.motionEmphasized.transform(fadeIn);
                  return Opacity(
                    opacity: fadeIn * fadeOut,
                    child: Transform.translate(
                      // Slide only when motion is on; fade-only otherwise.
                      offset: Offset(0, motionOn ? (1 - easedIn) * 28 : 0),
                      child: Transform.scale(
                        scale: motionOn ? 0.92 + 0.08 * easedIn : 1,
                        child: child,
                      ),
                    ),
                  );
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Card(
                    color: scheme.surfaceContainerHigh,
                    elevation: DesignTokens.elevationRaised,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(DesignTokens.radiusXl),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.spaceLg,
                        vertical: DesignTokens.spaceMd,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            child: AnimatedCheckmark(
                              size: widget.big ? 80 : 64,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.spaceSm),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              widget.message,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
