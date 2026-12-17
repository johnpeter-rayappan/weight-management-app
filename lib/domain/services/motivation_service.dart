import '../entities/goal.dart';
import '../entities/weight_entry.dart';
import 'goal_service.dart';
import 'streak_service.dart';

/// A motivational milestone. [achieved] is computed from real data, so
/// badges unlock exactly when the underlying behaviour happens.
class Badge {
  const Badge({
    required this.id,
    required this.title,
    required this.description,
    required this.achieved,
  });

  final String id;
  final String title;
  final String description;
  final bool achieved;
}

/// Daily motivation: a deterministic quote of the day plus badges.
/// Quotes are original, generic encouragement (safe to redistribute).
abstract final class MotivationService {
  static const List<String> _quotes = [
    'Small steps every day beat big steps once in a while.',
    'You do not have to be perfect, just consistent.',
    'The scale is one data point. Your habits are the story.',
    'Progress is progress, no matter how small.',
    'Take care of your body; it is the only place you live.',
    'Motivation gets you started. Routine keeps you going.',
    'Every healthy choice is a vote for the person you want to be.',
    'Do not compare your chapter one to someone else\'s chapter twenty.',
    'A year from now you will wish you had started today.',
    'Discipline is choosing what you want most over what you want now.',
    'Your future self is watching you right now through memories.',
    'It always seems impossible until it is done.',
    'Consistency compounds. Keep showing up.',
    'Health is not about the weight you lose, but the life you gain.',
  ];

  /// Same quote all day, rotating daily. Deterministic for testability.
  static String quoteOfTheDay(DateTime date) {
    final dayNumber = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(2000))
        .inDays;
    return _quotes[dayNumber % _quotes.length];
  }

  static List<Badge> badges({
    required List<WeightEntry> entries,
    required Goal? goal,
    required double? currentWeightKg,
  }) {
    final streak = StreakService.currentStreak(entries);
    final longest = StreakService.longestStreak(entries);
    final totalChange = (entries.length >= 2 && currentWeightKg != null)
        ? (entries
                    .reduce((a, b) =>
                        a.recordedAt.isBefore(b.recordedAt) ? a : b)
                    .weightKg -
                currentWeightKg)
            .abs()
        : 0.0;
    final goalProgress = (goal != null && currentWeightKg != null)
        ? GoalService.progressFraction(goal, currentWeightKg)
        : 0.0;

    return [
      Badge(
        id: 'first_log',
        title: 'First step',
        description: 'Log your first weigh-in',
        achieved: entries.isNotEmpty,
      ),
      Badge(
        id: 'streak_7',
        title: 'One-week streak',
        description: 'Log 7 days in a row',
        achieved: longest >= 7,
      ),
      Badge(
        id: 'streak_30',
        title: 'One-month streak',
        description: 'Log 30 days in a row',
        achieved: longest >= 30,
      ),
      Badge(
        id: 'logs_50',
        title: 'Dedicated tracker',
        description: 'Reach 50 weigh-ins',
        achieved: entries.length >= 50,
      ),
      Badge(
        id: 'change_5kg',
        title: '5 kg milestone',
        description: 'Move 5 kg from your first weigh-in',
        achieved: totalChange >= 5,
      ),
      Badge(
        id: 'goal_half',
        title: 'Halfway there',
        description: 'Reach 50% of your goal',
        achieved: goalProgress >= 0.5,
      ),
      Badge(
        id: 'goal_done',
        title: 'Goal achieved',
        description: 'Reach your target weight',
        achieved: goalProgress >= 1,
      ),
      Badge(
        id: 'on_fire',
        title: 'On fire',
        description: 'Current streak of 14+ days',
        achieved: streak >= 14,
      ),
    ];
  }
}
