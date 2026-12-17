import 'package:flutter_test/flutter_test.dart';
import 'package:weight_management_app/domain/entities/weight_entry.dart';
import 'package:weight_management_app/domain/services/stats_service.dart';
import 'package:weight_management_app/domain/services/streak_service.dart';

WeightEntry entry(DateTime at, double kg) => WeightEntry(
      id: '${at.microsecondsSinceEpoch}-$kg',
      weightKg: kg,
      recordedAt: at,
      slot: TimeSlot.morning,
    );

void main() {
  final today = DateTime(2026, 12, 17, 8);

  group('StreakService', () {
    test('current streak counts consecutive days ending today', () {
      final entries = [
        entry(today, 80),
        entry(today.subtract(const Duration(days: 1)), 80.2),
        entry(today.subtract(const Duration(days: 2)), 80.4),
        entry(today.subtract(const Duration(days: 4)), 80.6),
      ];
      expect(StreakService.currentStreak(entries, today: today), 3);
    });

    test('streak survives until end of today (yesterday anchor)', () {
      final entries = [
        entry(today.subtract(const Duration(days: 1)), 80),
        entry(today.subtract(const Duration(days: 2)), 80.2),
      ];
      expect(StreakService.currentStreak(entries, today: today), 2);
    });

    test('broken streak is zero', () {
      final entries = [entry(today.subtract(const Duration(days: 3)), 80)];
      expect(StreakService.currentStreak(entries, today: today), 0);
    });

    test('multiple timings in one day count once', () {
      final entries = [
        entry(today, 80),
        entry(today.add(const Duration(hours: 10)), 80.5),
        entry(today.subtract(const Duration(days: 1)), 80.2),
      ];
      expect(StreakService.currentStreak(entries, today: today), 2);
    });

    test('longest streak and consistency', () {
      final entries = [
        for (var i = 0; i < 10; i++)
          entry(today.subtract(Duration(days: i)), 80),
      ];
      expect(StreakService.longestStreak(entries), 10);
      expect(
        StreakService.consistency(entries, windowDays: 30, today: today),
        closeTo(10 / 30, 1e-9),
      );
    });
  });

  group('StatsService', () {
    test('daily representative is the last entry of the day', () {
      final entries = [
        entry(today, 80),
        entry(today.add(const Duration(hours: 12)), 80.6),
      ];
      final daily = StatsService.dailyRepresentatives(entries);
      expect(daily.single.weightKg, 80.6);
    });

    test('change over 7 days', () {
      final entries = [
        entry(today.subtract(const Duration(days: 7)), 82),
        entry(today, 81),
      ];
      expect(StatsService.changeOverDays(entries, 7), closeTo(-1, 1e-9));
    });

    test('observed weekly rate via regression', () {
      // Losing exactly 0.1 kg/day = 0.7 kg/week.
      final entries = [
        for (var i = 0; i <= 14; i++)
          entry(
            today.subtract(Duration(days: 14 - i)),
            82 - i * 0.1,
          ),
      ];
      expect(
        StatsService.observedWeeklyRateKg(entries, today: today),
        closeTo(-0.7, 0.001),
      );
    });

    test('empty history is handled', () {
      expect(StatsService.latest(const []), isNull);
      expect(StatsService.changeOverDays(const [], 7), isNull);
      expect(StatsService.observedWeeklyRateKg(const []), isNull);
    });
  });
}
