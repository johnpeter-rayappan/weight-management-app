import 'package:flutter_test/flutter_test.dart';
import 'package:weight_management_app/domain/entities/goal.dart';
import 'package:weight_management_app/domain/services/goal_service.dart';

void main() {
  final start = DateTime(2026, 12, 1);
  final goal = Goal(
    targetWeightKg: 75,
    targetDate: DateTime(2027, 3, 1),
    startWeightKg: 85,
    startDate: start,
  );

  group('GoalService', () {
    test('progress fraction', () {
      expect(GoalService.progressFraction(goal, 85), 0);
      expect(GoalService.progressFraction(goal, 80), 0.5);
      expect(GoalService.progressFraction(goal, 75), 1);
      expect(GoalService.progressFraction(goal, 70), 1); // clamped
    });

    test('achievement for loss and gain goals', () {
      expect(GoalService.isAchieved(goal, 74.9), isTrue);
      expect(GoalService.isAchieved(goal, 75.1), isFalse);
      final gainGoal = Goal(
        targetWeightKg: 70,
        targetDate: DateTime(2027, 3, 1),
        startWeightKg: 60,
        startDate: start,
      );
      expect(GoalService.isAchieved(gainGoal, 70), isTrue);
      expect(GoalService.isAchieved(gainGoal, 65), isFalse);
    });

    test('required weekly rate', () {
      // 5 kg to lose in exactly 10 weeks = -0.5 kg/week.
      final rate = GoalService.requiredWeeklyRateKg(
        goal,
        80,
        from: goal.targetDate.subtract(const Duration(days: 70)),
      );
      expect(rate, closeTo(-0.5, 1e-9));
    });

    test('required rate is null after the target date', () {
      expect(
        GoalService.requiredWeeklyRateKg(
          goal,
          80,
          from: goal.targetDate.add(const Duration(days: 1)),
        ),
        isNull,
      );
    });

    test('pace assessment bands', () {
      expect(GoalService.assessPace(-0.1), PaceAssessment.tooSlow);
      expect(GoalService.assessPace(-0.5), PaceAssessment.safe);
      expect(GoalService.assessPace(-0.9), PaceAssessment.aggressive);
      expect(GoalService.assessPace(-1.5), PaceAssessment.unsafe);
      expect(GoalService.assessPace(0.5), PaceAssessment.safe); // gain
    });

    test('projected date follows the observed trend', () {
      // 5 kg remaining at -0.5 kg/week = 10 weeks from Dec 1.
      final projected = GoalService.projectedDate(goal, 80, -0.5, from: start);
      expect(projected, start.add(const Duration(days: 70)));
    });

    test('no projection when trend moves away from target', () {
      expect(GoalService.projectedDate(goal, 80, 0.5, from: start), isNull);
      expect(GoalService.projectedDate(goal, 80, 0, from: start), isNull);
    });
  });
}
