import '../../core/utils/date_helpers.dart';
import '../entities/weight_entry.dart';

/// Aggregations over weight history for the dashboard and insights screens.
/// Entries may be in any order; functions sort internally where needed.
abstract final class StatsService {
  /// Most recent entry, or null when history is empty.
  static WeightEntry? latest(List<WeightEntry> entries) {
    if (entries.isEmpty) return null;
    return entries.reduce(
      (a, b) => a.recordedAt.isAfter(b.recordedAt) ? a : b,
    );
  }

  /// One representative weight per day: the day's last entry. Trend maths
  /// use this so multiple same-day timings don't skew averages.
  static List<WeightEntry> dailyRepresentatives(List<WeightEntry> entries) {
    final byDay = <String, WeightEntry>{};
    for (final entry in entries) {
      final key = DateHelpers.dayKey(entry.recordedAt);
      final existing = byDay[key];
      if (existing == null || entry.recordedAt.isAfter(existing.recordedAt)) {
        byDay[key] = entry;
      }
    }
    return byDay.values.toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  }

  /// Change between the latest weight and the representative weight closest
  /// to [daysAgo] days before it. Null when there is not enough history.
  static double? changeOverDays(List<WeightEntry> entries, int daysAgo) {
    final daily = dailyRepresentatives(entries);
    if (daily.length < 2) return null;
    final last = daily.last;
    final targetDay = DateHelpers.startOfDay(last.recordedAt)
        .subtract(Duration(days: daysAgo));
    WeightEntry? baseline;
    for (final entry in daily) {
      if (!DateHelpers.startOfDay(entry.recordedAt).isAfter(targetDay)) {
        baseline = entry;
      }
    }
    baseline ??= daily.first;
    if (baseline.id == last.id) return null;
    return last.weightKg - baseline.weightKg;
  }

  /// Mean of daily representative weights within the last [windowDays].
  static double? averageOverDays(
    List<WeightEntry> entries,
    int windowDays, {
    DateTime? today,
  }) {
    final end = DateHelpers.startOfDay(today ?? DateTime.now());
    final start = end.subtract(Duration(days: windowDays - 1));
    final inWindow = dailyRepresentatives(entries).where((e) {
      final day = DateHelpers.startOfDay(e.recordedAt);
      return !day.isBefore(start) && !day.isAfter(end);
    }).toList();
    if (inWindow.isEmpty) return null;
    final sum = inWindow.fold<double>(0, (acc, e) => acc + e.weightKg);
    return sum / inWindow.length;
  }

  static ({double minKg, double maxKg})? minMax(List<WeightEntry> entries) {
    if (entries.isEmpty) return null;
    var min = entries.first.weightKg;
    var max = entries.first.weightKg;
    for (final entry in entries) {
      if (entry.weightKg < min) min = entry.weightKg;
      if (entry.weightKg > max) max = entry.weightKg;
    }
    return (minKg: min, maxKg: max);
  }

  /// Observed rate of change in kg/week via least-squares regression over
  /// daily representatives in the last [windowDays]. Negative = losing.
  /// Null with fewer than two distinct days of data.
  static double? observedWeeklyRateKg(
    List<WeightEntry> entries, {
    int windowDays = 28,
    DateTime? today,
  }) {
    final end = DateHelpers.startOfDay(today ?? DateTime.now());
    final start = end.subtract(Duration(days: windowDays - 1));
    final points = dailyRepresentatives(entries).where((e) {
      final day = DateHelpers.startOfDay(e.recordedAt);
      return !day.isBefore(start) && !day.isAfter(end);
    }).toList();
    if (points.length < 2) return null;

    final origin = DateHelpers.startOfDay(points.first.recordedAt);
    final xs = points
        .map((e) => DateHelpers.daysBetween(origin, e.recordedAt).toDouble())
        .toList();
    final ys = points.map((e) => e.weightKg).toList();
    final n = points.length;
    final meanX = xs.reduce((a, b) => a + b) / n;
    final meanY = ys.reduce((a, b) => a + b) / n;
    var numerator = 0.0;
    var denominator = 0.0;
    for (var i = 0; i < n; i++) {
      numerator += (xs[i] - meanX) * (ys[i] - meanY);
      denominator += (xs[i] - meanX) * (xs[i] - meanX);
    }
    if (denominator == 0) return null;
    return numerator / denominator * 7; // per day → per week
  }
}
