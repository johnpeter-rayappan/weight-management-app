import '../../core/utils/date_helpers.dart';
import '../entities/weight_entry.dart';

/// Logging-consistency maths: streaks and coverage.
abstract final class StreakService {
  /// Distinct calendar days that have at least one entry.
  static Set<DateTime> loggedDays(List<WeightEntry> entries) =>
      entries.map((e) => DateHelpers.startOfDay(e.recordedAt)).toSet();

  /// Consecutive logged days ending today — or yesterday, so the streak
  /// is not shown as broken before the user has had a chance to log today.
  static int currentStreak(List<WeightEntry> entries, {DateTime? today}) {
    final days = loggedDays(entries);
    var cursor = DateHelpers.startOfDay(today ?? DateTime.now());
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int longestStreak(List<WeightEntry> entries) {
    final days = loggedDays(entries).toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      run = (previous != null && DateHelpers.daysBetween(previous, day) == 1)
          ? run + 1
          : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  /// Fraction (0–1) of the last [windowDays] days with at least one entry.
  static double consistency(
    List<WeightEntry> entries, {
    int windowDays = 30,
    DateTime? today,
  }) {
    if (windowDays <= 0) return 0;
    final end = DateHelpers.startOfDay(today ?? DateTime.now());
    final start = end.subtract(Duration(days: windowDays - 1));
    final days = loggedDays(entries)
        .where((d) => !d.isBefore(start) && !d.isAfter(end))
        .length;
    return days / windowDays;
  }
}
