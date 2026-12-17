import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/services/stats_service.dart';
import '../../../domain/services/streak_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/atoms/empty_state.dart';
import '../../../shared/widgets/atoms/section_header.dart';
import '../../../shared/widgets/atoms/stagger_in.dart';
import '../../../shared/widgets/atoms/stat_card.dart';
import '../../../shared/widgets/molecules/date_range_selector.dart';
import '../../../shared/widgets/molecules/stat_grid.dart';
import '../../../shared/widgets/organisms/weight_chart.dart';
import '../../../shared/widgets/templates/adaptive_page.dart';

/// Trends screen: chart with 7/30/90-day/all ranges plus summary stats.
/// Works with weight history alone — no profile needed.
class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});

  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  DateRangeOption _range = DateRangeOption.month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(weightEntriesProvider);
    final goal = ref.watch(goalProvider);
    final unitSystem = ref.watch(unitSystemProvider);

    if (entries.isEmpty) {
      return EmptyState(
        icon: Icons.show_chart,
        title: l10n.noDataYet,
        message: l10n.logMoreForChart,
      );
    }

    final windowDays = _range.days;
    final chartEntries = windowDays == null
        ? entries
        : entries.where((e) {
            final cutoff = DateHelpers.startOfDay(DateTime.now())
                .subtract(Duration(days: windowDays - 1));
            return !DateHelpers.startOfDay(e.recordedAt).isBefore(cutoff);
          }).toList();

    final average7 = StatsService.averageOverDays(entries, 7);
    final minMax = StatsService.minMax(entries);
    final observedRate = StatsService.observedWeeklyRateKg(entries);
    final consistency = StreakService.consistency(entries);
    final longestStreak = StreakService.longestStreak(entries);

    final chartCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spaceMd),
        child: WeightChart(
          entries: chartEntries,
          unitSystem: unitSystem,
          goalWeightKg: goal?.targetWeightKg,
        ),
      ),
    );

    final stats = StatGrid(
      children: [
        StatCard(
          label: l10n.weeklyAverage,
          value: average7 == null
              ? '—'
              : UnitConverter.formatWeight(average7, unitSystem),
          animatedValue: average7,
          valueFormatter: (kg) =>
              UnitConverter.formatWeight(kg, unitSystem),
          icon: Icons.functions,
        ),
        StatCard(
          label: l10n.observedRate,
          value: observedRate == null
              ? '—'
              : '${UnitConverter.formatWeightChange(observedRate, unitSystem)}${l10n.perWeek}',
          icon: Icons.speed_outlined,
        ),
        StatCard(
          label: l10n.minWeight,
          value: minMax == null
              ? '—'
              : UnitConverter.formatWeight(minMax.minKg, unitSystem),
          animatedValue: minMax?.minKg,
          valueFormatter: (kg) =>
              UnitConverter.formatWeight(kg, unitSystem),
          icon: Icons.arrow_downward,
        ),
        StatCard(
          label: l10n.maxWeight,
          value: minMax == null
              ? '—'
              : UnitConverter.formatWeight(minMax.maxKg, unitSystem),
          animatedValue: minMax?.maxKg,
          valueFormatter: (kg) =>
              UnitConverter.formatWeight(kg, unitSystem),
          icon: Icons.arrow_upward,
        ),
        StatCard(
          label: l10n.consistency,
          value: '${(consistency * 100).round()}%',
          animatedValue: consistency * 100,
          valueFormatter: (v) => '${v.round()}%',
          icon: Icons.event_available_outlined,
        ),
        StatCard(
          label: l10n.streak,
          value: '$longestStreak ${l10n.days}',
          animatedValue: longestStreak.toDouble(),
          valueFormatter: (v) => '${v.round()} ${l10n.days}',
          caption: l10n.bestStreak,
          icon: Icons.local_fire_department_outlined,
        ),
      ],
    );

    final sizeClass = Breakpoints.of(context);
    return AdaptivePage(
      maxWidth: DesignTokens.maxDashboardWidth,
      children: [
        // Full width, edges aligned with the chart card below.
        DateRangeSelector(
          selected: _range,
          onChanged: (range) => setState(() => _range = range),
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        if (sizeClass.isCompact) ...[
          StaggerIn(index: 0, child: chartCard),
          StaggerIn(
            index: 1,
            child: SectionHeader(title: l10n.insights),
          ),
          StaggerIn(index: 2, child: stats),
        ] else
          // Tablet/desktop: chart beside the stat grid.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: StaggerIn(index: 0, child: chartCard),
              ),
              const SizedBox(width: DesignTokens.spaceLg),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StaggerIn(
                      index: 1,
                      child: SectionHeader(title: l10n.insights),
                    ),
                    StaggerIn(index: 2, child: stats),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}
