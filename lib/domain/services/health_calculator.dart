import '../entities/user_profile.dart';

enum BmiCategory { underweight, healthy, overweight, obese }

/// Pure health calculations: BMI, BMR (Mifflin–St Jeor), TDEE, and
/// calorie targets. No state; every function is unit-testable.
///
/// These are population-level estimates for guidance only — not medical
/// advice. The UI labels them as such.
abstract final class HealthCalculator {
  /// Body Mass Index: kg / m².
  static double bmi({required double weightKg, required double heightCm}) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  /// WHO BMI categories.
  static BmiCategory bmiCategory(double bmi) {
    if (bmi < 18.5) return BmiCategory.underweight;
    if (bmi < 25) return BmiCategory.healthy;
    if (bmi < 30) return BmiCategory.overweight;
    return BmiCategory.obese;
  }

  /// Healthy weight range (kg) for a height, from BMI 18.5–24.9.
  static ({double minKg, double maxKg}) healthyWeightRange(double heightCm) {
    final heightM = heightCm / 100;
    return (minKg: 18.5 * heightM * heightM, maxKg: 24.9 * heightM * heightM);
  }

  /// Basal Metabolic Rate via the Mifflin–St Jeor equation (kcal/day).
  static double bmr({
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required Sex sex,
  }) {
    final base = 10 * weightKg + 6.25 * heightCm - 5 * ageYears;
    return sex == Sex.male ? base + 5 : base - 161;
  }

  /// Total Daily Energy Expenditure: BMR × activity multiplier (kcal/day).
  static double tdee({
    required double weightKg,
    required UserProfile profile,
    DateTime? on,
  }) {
    final base = bmr(
      weightKg: weightKg,
      heightCm: profile.heightCm,
      ageYears: profile.ageOn(on ?? DateTime.now()),
      sex: profile.sex,
    );
    return base * profile.activityLevel.multiplier;
  }

  /// Daily calorie target to change weight at [weeklyChangeKg] kg/week.
  /// 1 kg of body mass ≈ 7,700 kcal. Negative [weeklyChangeKg] = loss.
  /// The result is floored at a conservative minimum for safety.
  static double calorieTarget({
    required double tdeeKcal,
    required double weeklyChangeKg,
    required Sex sex,
  }) {
    const kcalPerKg = 7700.0;
    final dailyDelta = weeklyChangeKg * kcalPerKg / 7;
    final floor = sex == Sex.male ? 1500.0 : 1200.0;
    final target = tdeeKcal + dailyDelta;
    return target < floor ? floor : target;
  }
}
