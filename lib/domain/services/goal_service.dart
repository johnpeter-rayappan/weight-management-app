import '../../core/constants/app_constants.dart';
import '../../core/utils/date_helpers.dart';
import '../entities/goal.dart';

enum PaceAssessment { tooSlow, safe, aggressive, unsafe }

/// Goal maths: progress, required pace, and projected completion.
abstract final class GoalService {
  /// Fraction of the way from start weight to target weight, clamped 0–1.
  static double progressFraction(Goal goal, double currentWeightKg) {
    final total = goal.startWeightKg - goal.targetWeightKg;
    if (total == 0) return 1;
    final done = goal.startWeightKg - currentWeightKg;
    return (done / total).clamp(0.0, 1.0);
  }

  static bool isAchieved(Goal goal, double currentWeightKg) {
    final loss = goal.isLoss;
    if (loss == null) return currentWeightKg == goal.targetWeightKg;
    return loss
        ? currentWeightKg <= goal.targetWeightKg
        : currentWeightKg >= goal.targetWeightKg;
  }

  /// Signed kg/week needed from [from] (default today) to hit the target
  /// date. Negative = loss required. Returns null if the date has passed.
  static double? requiredWeeklyRateKg(
    Goal goal,
    double currentWeightKg, {
    DateTime? from,
  }) {
    final days = DateHelpers.daysBetween(from ?? DateTime.now(), goal.targetDate);
    if (days <= 0) return null;
    final remainingKg = goal.targetWeightKg - currentWeightKg;
    return remainingKg / (days / 7);
  }

  /// Classifies a required pace against safe-change guidance
  /// (0.25–1.0 kg/week). Maintenance goals are always "safe".
  static PaceAssessment assessPace(double weeklyRateKg) {
    final magnitude = weeklyRateKg.abs();
    if (magnitude < AppConstants.safeMinWeeklyChangeKg) {
      return PaceAssessment.tooSlow;
    }
    if (magnitude <= 0.75) return PaceAssessment.safe;
    if (magnitude <= AppConstants.safeMaxWeeklyChangeKg) {
      return PaceAssessment.aggressive;
    }
    return PaceAssessment.unsafe;
  }

  /// Projected completion date if weight keeps changing at
  /// [observedWeeklyRateKg] (signed). Null when the trend is flat or
  /// moving away from the target.
  static DateTime? projectedDate(
    Goal goal,
    double currentWeightKg,
    double observedWeeklyRateKg, {
    DateTime? from,
  }) {
    final remainingKg = goal.targetWeightKg - currentWeightKg;
    if (remainingKg == 0) return from ?? DateTime.now();
    if (observedWeeklyRateKg == 0) return null;
    if ((remainingKg < 0) != (observedWeeklyRateKg < 0)) return null;
    final weeks = remainingKg / observedWeeklyRateKg;
    return (from ?? DateTime.now()).add(Duration(days: (weeks * 7).round()));
  }
}
