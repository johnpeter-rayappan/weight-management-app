import 'package:flutter_test/flutter_test.dart';
import 'package:weight_management_app/domain/entities/user_profile.dart';
import 'package:weight_management_app/domain/services/health_calculator.dart';

void main() {
  group('BMI', () {
    test('computes kg/m²', () {
      expect(
        HealthCalculator.bmi(weightKg: 70, heightCm: 175),
        closeTo(22.857, 0.001),
      );
    });

    test('WHO categories at boundaries', () {
      expect(HealthCalculator.bmiCategory(18.4), BmiCategory.underweight);
      expect(HealthCalculator.bmiCategory(18.5), BmiCategory.healthy);
      expect(HealthCalculator.bmiCategory(24.9), BmiCategory.healthy);
      expect(HealthCalculator.bmiCategory(25), BmiCategory.overweight);
      expect(HealthCalculator.bmiCategory(29.9), BmiCategory.overweight);
      expect(HealthCalculator.bmiCategory(30), BmiCategory.obese);
    });

    test('healthy weight range for 175 cm', () {
      final range = HealthCalculator.healthyWeightRange(175);
      expect(range.minKg, closeTo(56.66, 0.01));
      expect(range.maxKg, closeTo(76.26, 0.01));
    });
  });

  group('BMR (Mifflin–St Jeor)', () {
    test('male', () {
      // 10*70 + 6.25*175 - 5*30 + 5 = 1648.75
      expect(
        HealthCalculator.bmr(
          weightKg: 70,
          heightCm: 175,
          ageYears: 30,
          sex: Sex.male,
        ),
        closeTo(1648.75, 0.001),
      );
    });

    test('female', () {
      // 10*60 + 6.25*165 - 5*30 - 161 = 1320.25
      expect(
        HealthCalculator.bmr(
          weightKg: 60,
          heightCm: 165,
          ageYears: 30,
          sex: Sex.female,
        ),
        closeTo(1320.25, 0.001),
      );
    });
  });

  group('TDEE and calorie target', () {
    final profile = UserProfile(
      heightCm: 175,
      dateOfBirth: DateTime(1996, 1, 1),
      sex: Sex.male,
      activityLevel: ActivityLevel.moderatelyActive,
    );

    test('TDEE = BMR × activity multiplier', () {
      final tdee = HealthCalculator.tdee(
        weightKg: 70,
        profile: profile,
        on: DateTime(2026, 1, 1), // age 30
      );
      expect(tdee, closeTo(1648.75 * 1.55, 0.01));
    });

    test('losing 0.5 kg/week subtracts ~550 kcal/day', () {
      final target = HealthCalculator.calorieTarget(
        tdeeKcal: 2500,
        weeklyChangeKg: -0.5,
        sex: Sex.male,
      );
      expect(target, closeTo(1950, 0.01));
    });

    test('calorie target respects the safety floor', () {
      final target = HealthCalculator.calorieTarget(
        tdeeKcal: 1600,
        weeklyChangeKg: -1,
        sex: Sex.female,
      );
      expect(target, 1200);
    });
  });
}
