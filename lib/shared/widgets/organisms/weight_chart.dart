import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/entities/weight_entry.dart';
import '../../../domain/services/stats_service.dart';
import '../../../l10n/app_localizations.dart';

/// Organism: weight trend line chart with an optional goal line.
/// Plots one point per day (the day's last weigh-in) so multiple daily
/// timings don't distort the trend.
///
/// Accessibility: axis labels use onSurfaceVariant on the card
/// surface (AA), the goal line is dashed AND labelled (never color
/// alone), a text legend sits under the chart, touch tooltips use
/// inverse-surface colors, and the whole chart exposes a spoken
/// summary (latest / lowest / highest) to assistive tech.
class WeightChart extends StatelessWidget {
  const WeightChart({
    super.key,
    required this.entries,
    required this.unitSystem,
    this.goalWeightKg,
    this.height,
  });

  final List<WeightEntry> entries;
  final UnitSystem unitSystem;
  final double? goalWeightKg;

  /// Defaults to the compact/wide chart-height tokens by window size.
  final double? height;

  double _display(double kg) => unitSystem == UnitSystem.metric
      ? kg
      : UnitConverter.kgToLb(kg);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizeClass = Breakpoints.of(context);
    final chartHeight = height ??
        (sizeClass.isCompact
            ? DesignTokens.chartHeightCompact
            : DesignTokens.chartHeightWide);
    final daily = StatsService.dailyRepresentatives(entries);

    if (daily.isEmpty) {
      return SizedBox(
        height: chartHeight,
        child: Center(child: Text(l10n.noDataYet)),
      );
    }
    if (daily.length == 1) {
      return SizedBox(
        height: chartHeight,
        child: Center(child: Text(l10n.logMoreForChart)),
      );
    }

    final origin = DateHelpers.startOfDay(daily.first.recordedAt);
    final spots = daily
        .map(
          (e) => FlSpot(
            DateHelpers.daysBetween(origin, e.recordedAt).toDouble(),
            _display(e.weightKg),
          ),
        )
        .toList();

    final values = spots.map((s) => s.y).toList();
    if (goalWeightKg != null) values.add(_display(goalWeightKg!));
    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    final padding = (maxY - minY).abs() < 1 ? 1.0 : (maxY - minY) * 0.15;
    final maxX = spots.last.x;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final unit = UnitConverter.weightUnit(unitSystem);
    final axisStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    // Spoken summary so the trend is not visual-only.
    final latest = daily.last.weightKg;
    final summary = '${l10n.weightTrendChart}. '
        '${l10n.currentWeight}: ${UnitConverter.formatWeight(latest, unitSystem)}. '
        '${l10n.minWeight}: ${UnitConverter.formatWeight(daily.map((e) => e.weightKg).reduce((a, b) => a < b ? a : b), unitSystem)}. '
        '${l10n.maxWeight}: ${UnitConverter.formatWeight(daily.map((e) => e.weightKg).reduce((a, b) => a > b ? a : b), unitSystem)}.'
        '${goalWeightKg == null ? '' : ' ${l10n.goal}: ${UnitConverter.formatWeight(goalWeightKg!, unitSystem)}.'}';

    return Semantics(
      label: summary,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: chartHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // At most ~5 date labels, fewer on narrow screens,
                  // so labels never collide.
                  final maxLabels =
                      constraints.maxWidth < 360 ? 3 : 5;
                  final interval = maxX <= 0
                      ? 1.0
                      : (maxX / (maxLabels - 1)).ceilToDouble().clamp(1.0, 365.0);
                  return LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: maxX == 0 ? 1 : maxX,
                      minY: minY - padding,
                      maxY: maxY + padding,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: 0.6),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize:
                                DesignTokens.chartAxisReservedWidth,
                            getTitlesWidget: (value, meta) => Text(
                              '${value.toStringAsFixed(0)} $unit',
                              style: axisStyle,
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize:
                                DesignTokens.chartAxisReservedHeight,
                            interval: interval,
                            getTitlesWidget: (value, meta) {
                              final date =
                                  origin.add(Duration(days: value.round()));
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: DesignTokens.spaceSm,
                                ),
                                child: Text(
                                  DateFormat.MMMd(locale).format(date),
                                  style: axisStyle,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      extraLinesData: goalWeightKg == null
                          ? null
                          : ExtraLinesData(
                              horizontalLines: [
                                HorizontalLine(
                                  y: _display(goalWeightKg!),
                                  color: theme.colorScheme.tertiary,
                                  strokeWidth: 1.5,
                                  dashArray: [6, 4],
                                  label: HorizontalLineLabel(
                                    show: true,
                                    labelResolver: (_) => l10n.goal,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                      color: theme.colorScheme.tertiary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      lineTouchData: LineTouchData(
                        touchSpotThreshold: 24,
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) =>
                              theme.colorScheme.inverseSurface,
                          getTooltipItems: (touchedSpots) =>
                              touchedSpots.map((spot) {
                            final date =
                                origin.add(Duration(days: spot.x.round()));
                            return LineTooltipItem(
                              '${DateFormat.MMMd(locale).format(date)}\n'
                              '${spot.y.toStringAsFixed(1)} $unit',
                              theme.textTheme.bodyMedium!.copyWith(
                                color: theme.colorScheme.onInverseSurface,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          curveSmoothness: 0.25,
                          barWidth: 3,
                          color: theme.colorScheme.primary,
                          dotData: FlDotData(
                            show: spots.length <= 31,
                            getDotPainter: (spot, percent, bar, index) =>
                                FlDotCirclePainter(
                              radius: 3.5,
                              color: theme.colorScheme.primary,
                              strokeWidth: 1.5,
                              strokeColor: theme.colorScheme.surface,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.12),
                          ),
                        ),
                      ],
                    ),
                    // Line draw-in on load and smooth morph on
                    // range/data change (instant when motion off).
                    duration: Breakpoints.motion(
                      context,
                      DesignTokens.motionChart,
                    ),
                    curve: DesignTokens.motionEmphasized,
                  );
                },
              ),
            ),
            const SizedBox(height: DesignTokens.spaceSm),
            // Text legend: series identified by label + line style,
            // not color alone.
            Wrap(
              spacing: DesignTokens.spaceMd,
              runSpacing: DesignTokens.spaceXs,
              children: [
                _LegendItem(
                  color: theme.colorScheme.primary,
                  dashed: false,
                  label: l10n.weight,
                ),
                if (goalWeightKg != null)
                  _LegendItem(
                    color: theme.colorScheme.tertiary,
                    dashed: true,
                    label: l10n.goal,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.dashed,
    required this.label,
  });

  final Color color;
  final bool dashed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 24,
          height: 12,
          child: CustomPaint(
            painter: _LegendLinePainter(color: color, dashed: dashed),
          ),
        ),
        const SizedBox(width: DesignTokens.spaceXs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _LegendLinePainter extends CustomPainter {
  const _LegendLinePainter({required this.color, required this.dashed});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = dashed ? 1.5 : 3
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    if (!dashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      return;
    }
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(x + 6, y), paint);
      x += 10;
    }
  }

  @override
  bool shouldRepaint(_LegendLinePainter oldDelegate) =>
      color != oldDelegate.color || dashed != oldDelegate.dashed;
}
