import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/entities/goal.dart';
import '../../../domain/services/goal_service.dart';
import '../../../l10n/app_localizations.dart';
import '../atoms/progress_ring.dart';

/// Organism: goal progress summary (ring + remaining + required pace).
class GoalProgressCard extends StatelessWidget {
  const GoalProgressCard({
    super.key,
    required this.goal,
    required this.currentWeightKg,
    required this.unitSystem,
    this.onTap,
  });

  final Goal goal;
  final double currentWeightKg;
  final UnitSystem unitSystem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fraction = GoalService.progressFraction(goal, currentWeightKg);
    final remainingKg = (goal.targetWeightKg - currentWeightKg).abs();
    final achieved = GoalService.isAchieved(goal, currentWeightKg);
    final requiredRate =
        GoalService.requiredWeeklyRateKg(goal, currentWeightKg);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final ring = ProgressRing(
                fraction: fraction,
                centerLabel: '${(fraction * 100).round()}%',
                caption: l10n.ofGoal,
                size: 96,
              );
              final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      achieved
                          ? l10n.goalAchieved
                          : '${UnitConverter.formatWeight(remainingKg, unitSystem)} ${l10n.toGo}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.spaceXs),
                    Text(
                      '${l10n.target}: '
                      '${UnitConverter.formatWeight(goal.targetWeightKg, unitSystem)}'
                      ' · ${DateHelpers.formatDay(goal.targetDate, locale)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (requiredRate != null && !achieved)
                      Text(
                        '${l10n.requiredPace}: '
                        '${UnitConverter.formatWeightChange(requiredRate, unitSystem)}/${l10n.week}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                );
              // Ring beside text normally; stacked when narrow or
              // text is enlarged so nothing is squeezed.
              final stack = constraints.maxWidth < DesignTokens.stackBelowWidth ||
                  MediaQuery.textScalerOf(context).scale(1) >
                      DesignTokens.largeTextScale;
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ring,
                    const SizedBox(height: DesignTokens.spaceMd),
                    details,
                  ],
                );
              }
              return Row(
                children: [
                  ring,
                  const SizedBox(width: DesignTokens.spaceMd),
                  Expanded(child: details),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
