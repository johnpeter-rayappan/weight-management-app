import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/entities/weight_entry.dart';
import '../../../domain/services/health_calculator.dart';
import '../../../domain/services/motivation_service.dart';
import '../../../domain/services/stats_service.dart';
import '../../../domain/services/streak_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/atoms/animated_checkmark.dart';
import '../../../shared/widgets/atoms/section_header.dart';
import '../../../shared/widgets/atoms/stagger_in.dart';
import '../../../shared/widgets/atoms/stat_card.dart';
import '../../../shared/widgets/molecules/celebration_overlay.dart';
import '../../../shared/widgets/molecules/confirm_dialog.dart';
import '../../../shared/widgets/molecules/quick_weight_entry.dart';
import '../../../shared/widgets/molecules/stat_grid.dart';
import '../../../shared/widgets/organisms/badges_row.dart';
import '../../../shared/widgets/organisms/goal_progress_card.dart';
import '../../../shared/widgets/organisms/weight_chart.dart';
import '../../../shared/widgets/templates/adaptive_page.dart';

/// Home screen. Deliberately zero-friction: no account, no setup — the
/// first thing on screen is today's weight entry, followed by current
/// weight, trend, and basic stats. Everything else is secondary.
///
/// Adaptive layout (M3 window size classes):
/// - compact: single column, entry → stats → chart → secondary.
/// - medium/expanded: two columns — entry, stats and habits on the
///   left; trend chart, goal, quote and badges on the right — capped
///   at the dashboard max width and centred.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, required this.onOpenGoals});

  final VoidCallback onOpenGoals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(weightEntriesProvider);
    final profile = ref.watch(profileProvider);
    final goal = ref.watch(goalProvider);
    final unitSystem = ref.watch(unitSystemProvider);
    final latestKg = ref.watch(latestWeightKgProvider);
    final sizeClass = Breakpoints.of(context);

    final change7 = StatsService.changeOverDays(entries, 7);
    final change30 = StatsService.changeOverDays(entries, 30);
    final streak = StreakService.currentStreak(entries);

    IconData trendIcon(double? change) {
      if (change == null || change == 0) return Icons.trending_flat;
      return change < 0 ? Icons.trending_down : Icons.trending_up;
    }

    final entryAndStats = <Widget>[
      // 1) Quick entry — the core daily interaction.
      QuickWeightEntry(
        unitSystem: unitSystem,
        initialWeightKg: latestKg,
        onSave: (kg) async {
          final now = DateTime.now();
          final entriesBefore = ref.read(weightEntriesProvider);
          await ref.read(weightEntriesProvider.notifier).add(
                weightKg: kg,
                recordedAt: now,
                slot: TimeSlot.fromTime(now),
              );
          if (!context.mounted) return;
          // Motivational payoff, computed from before vs after:
          // goal/badge unlocks get the big celebration, streak
          // extensions and everyday logs get encouragement.
          // Non-blocking overlay — logging is never delayed.
          final celebration = weightSavedCelebration(
            l10n: l10n,
            entriesBefore: entriesBefore,
            entriesAfter: ref.read(weightEntriesProvider),
            goal: goal,
          );
          CelebrationOverlay.show(
            context,
            message: celebration.message,
            big: celebration.big,
          );
        },
      ),
      const SizedBox(height: DesignTokens.spaceMd),
      // 2) Basic stats — visible right away, profile or not.
      StatGrid(
        children: [
          StatCard(
            label: l10n.currentWeight,
            value: latestKg == null
                ? '—'
                : UnitConverter.formatWeight(latestKg, unitSystem),
            animatedValue: latestKg,
            valueFormatter: (kg) =>
                UnitConverter.formatWeight(kg, unitSystem),
            icon: Icons.monitor_weight_outlined,
          ),
          StatCard(
            label: l10n.streak,
            value: '$streak ${l10n.days}',
            animatedValue: streak.toDouble(),
            valueFormatter: (v) => '${v.round()} ${l10n.days}',
            // Flame pulses when today's log extends the streak.
            pulseTrigger: streak,
            icon: Icons.local_fire_department_outlined,
          ),
          StatCard(
            label: l10n.change7Days,
            value: change7 == null
                ? '—'
                : UnitConverter.formatWeightChange(change7, unitSystem),
            animatedValue: change7,
            valueFormatter: (kg) =>
                UnitConverter.formatWeightChange(kg, unitSystem),
            icon: trendIcon(change7),
          ),
          StatCard(
            label: l10n.change30Days,
            value: change30 == null
                ? '—'
                : UnitConverter.formatWeightChange(change30, unitSystem),
            animatedValue: change30,
            valueFormatter: (kg) =>
                UnitConverter.formatWeightChange(kg, unitSystem),
            icon: trendIcon(change30),
          ),
          // BMI only when the optional profile height exists.
          if (profile != null && latestKg != null)
            _BmiCard(
              weightKg: latestKg,
              heightCm: profile.heightCm,
              unitSystem: unitSystem,
            ),
        ],
      ),
      const _HabitsCard(),
    ];

    final trendAndMotivation = <Widget>[
      SectionHeader(title: l10n.weightTrend),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          child: WeightChart(
            entries: entries,
            unitSystem: unitSystem,
            goalWeightKg: goal?.targetWeightKg,
          ),
        ),
      ),
      if (goal != null && latestKg != null) ...[
        SectionHeader(title: l10n.goal),
        GoalProgressCard(
          goal: goal,
          currentWeightKg: latestKg,
          unitSystem: unitSystem,
          onTap: onOpenGoals,
        ),
      ],
      SectionHeader(title: l10n.quoteOfTheDay),
      Card(
        child: ListTile(
          leading: const Icon(Icons.format_quote),
          title: Text(MotivationService.quoteOfTheDay(DateTime.now())),
        ),
      ),
      SectionHeader(title: l10n.achievements),
      BadgesRow(
        badges: MotivationService.badges(
          entries: entries,
          goal: goal,
          currentWeightKg: latestKg,
        ),
      ),
    ];

    // Staggered cascade on first load (capped, runs once, instant
    // when motion is off) so the dashboard feels alive, not static.
    List<Widget> staggered(List<Widget> items, int startIndex) => [
          for (var i = 0; i < items.length; i++)
            StaggerIn(index: startIndex + i, child: items[i]),
        ];

    final disclaimer = Padding(
      padding: const EdgeInsets.only(top: DesignTokens.spaceLg),
      child: Text(
        l10n.disclaimer,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
        textAlign: TextAlign.center,
      ),
    );

    return AdaptivePage(
      maxWidth: DesignTokens.maxDashboardWidth,
      children: [
        if (sizeClass.isCompact) ...[
          ...staggered(entryAndStats, 0),
          ...staggered(trendAndMotivation, entryAndStats.length),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: staggered(entryAndStats, 0),
                ),
              ),
              const SizedBox(width: DesignTokens.spaceLg),
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: staggered(trendAndMotivation, 2),
                ),
              ),
            ],
          ),
        disclaimer,
      ],
    );
  }
}

class _BmiCard extends StatelessWidget {
  const _BmiCard({
    required this.weightKg,
    required this.heightCm,
    required this.unitSystem,
  });

  final double weightKg;
  final double heightCm;
  final UnitSystem unitSystem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bmi = HealthCalculator.bmi(weightKg: weightKg, heightCm: heightCm);
    final category = HealthCalculator.bmiCategory(bmi);
    final categoryLabel = switch (category) {
      BmiCategory.underweight => l10n.bmiUnderweight,
      BmiCategory.healthy => l10n.bmiHealthy,
      BmiCategory.overweight => l10n.bmiOverweight,
      BmiCategory.obese => l10n.bmiObese,
    };
    final range = HealthCalculator.healthyWeightRange(heightCm);
    return StatCard(
      label: l10n.bmi,
      value: bmi.toStringAsFixed(1),
      caption: '$categoryLabel · ${l10n.healthyRange}: '
          '${UnitConverter.formatWeight(range.minKg, unitSystem)} – '
          '${UnitConverter.formatWeight(range.maxKg, unitSystem)}',
      icon: Icons.favorite_outline,
    );
  }
}

/// Water + steps quick-add. Secondary habit tracking; never blocks logging.
class _HabitsCard extends ConsumerWidget {
  const _HabitsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final unitSystem = ref.watch(unitSystemProvider);
    final today = DateTime.now();

    final waterTodayMl = ref
        .watch(waterEntriesProvider)
        .where((e) => DateHelpers.isSameDay(e.recordedAt, today))
        .fold<int>(0, (sum, e) => sum + e.amountMl);
    final stepsToday = ref
        .watch(activityEntriesProvider)
        .where((e) => DateHelpers.isSameDay(e.recordedAt, today))
        .fold<int>(0, (sum, e) => sum + e.steps);
    final waterFraction = settings.waterGoalMl == 0
        ? 0.0
        : (waterTodayMl / settings.waterGoalMl).clamp(0.0, 1.0);

    // Label + action side by side when they fit; stacked with a
    // full-width action button when narrow or text is enlarged,
    // instead of a content-width button orphaned on its own line.
    Widget habitRow({
      required IconData icon,
      required String label,
      required Widget action,
      bool done = false,
    }) {
      final labelRow = Row(
        children: [
          // Habit goal reached: icon flips to a drawn-in check.
          AnimatedSwitcher(
            duration: Breakpoints.motion(
              context,
              DesignTokens.motionMedium,
            ),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: done
                ? const AnimatedCheckmark(
                    key: ValueKey('done'),
                    size: DesignTokens.iconMd,
                    showCircle: false,
                  )
                : Icon(icon, key: const ValueKey('pending')),
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      );
      return LayoutBuilder(
        builder: (context, constraints) {
          final stack = constraints.maxWidth < DesignTokens.stackBelowWidth ||
              MediaQuery.textScalerOf(context).scale(1) >
                  DesignTokens.largeTextScale;
          if (stack) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                labelRow,
                const SizedBox(height: DesignTokens.spaceSm),
                action,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: labelRow),
              const SizedBox(width: DesignTokens.spaceSm),
              action,
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.waterToday),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                habitRow(
                  done: waterFraction >= 1,
                  icon: Icons.water_drop_outlined,
                  label:
                      '${UnitConverter.formatWater(waterTodayMl, unitSystem)}'
                      ' / ${UnitConverter.formatWater(settings.waterGoalMl, unitSystem)}',
                  action: FilledButton.tonalIcon(
                    onPressed: () => ref
                        .read(waterEntriesProvider.notifier)
                        .add(AppConstants.waterGlassMl),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addGlass),
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceSm),
                Semantics(
                  label: l10n.waterToday,
                  value: '${(waterFraction * 100).round()}%',
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: waterFraction),
                    // Water fill rises smoothly as glasses are added.
                    duration: Breakpoints.motion(
                      context,
                      DesignTokens.motionCountUp,
                    ),
                    curve: DesignTokens.motionEmphasized,
                    builder: (context, value, _) =>
                        LinearProgressIndicator(
                      value: value,
                      minHeight: DesignTokens.spaceSm,
                      borderRadius:
                          BorderRadius.circular(DesignTokens.radiusPill),
                    ),
                  ),
                ),
                const Divider(height: DesignTokens.spaceLg),
                habitRow(
                  done: settings.stepGoal > 0 &&
                      stepsToday >= settings.stepGoal,
                  icon: Icons.directions_walk,
                  label:
                      '${l10n.stepsToday}: $stepsToday / ${settings.stepGoal}',
                  action: FilledButton.tonalIcon(
                    onPressed: () => _showActivityDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addActivity),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showActivityDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final stepsController = TextEditingController();
    final minutesController = TextEditingController();
    final labelController = TextEditingController();

    final confirmed = await showConfirmDialog(
      context,
      title: l10n.addActivity,
      confirmLabel: l10n.add,
      cancelLabel: l10n.cancel,
      // Scrollable so keyboard + large text never overflow.
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: stepsController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.steps),
            ),
            const SizedBox(height: DesignTokens.spaceSm),
            TextField(
              controller: minutesController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.activeMinutes),
            ),
            const SizedBox(height: DesignTokens.spaceSm),
            TextField(
              controller: labelController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.activityLabel),
            ),
          ],
        ),
      ),
    );

    if (confirmed) {
      await ref.read(activityEntriesProvider.notifier).add(
            steps: int.tryParse(stepsController.text.trim()) ?? 0,
            activeMinutes: int.tryParse(minutesController.text.trim()) ?? 0,
            label: labelController.text.trim(),
          );
    }
    stepsController.dispose();
    minutesController.dispose();
    labelController.dispose();
  }
}
