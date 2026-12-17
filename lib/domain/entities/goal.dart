/// A weight goal: reach [targetWeightKg] by [targetDate], starting from
/// [startWeightKg] on [startDate]. The start snapshot lets progress be
/// computed even after older entries are deleted.
class Goal {
  const Goal({
    required this.targetWeightKg,
    required this.targetDate,
    required this.startWeightKg,
    required this.startDate,
  });

  final double targetWeightKg;
  final DateTime targetDate;
  final double startWeightKg;
  final DateTime startDate;

  /// True when the goal is to lose weight, false to gain, null to maintain.
  bool? get isLoss {
    if (targetWeightKg < startWeightKg) return true;
    if (targetWeightKg > startWeightKg) return false;
    return null;
  }

  Goal copyWith({
    double? targetWeightKg,
    DateTime? targetDate,
    double? startWeightKg,
    DateTime? startDate,
  }) {
    return Goal(
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetDate: targetDate ?? this.targetDate,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      startDate: startDate ?? this.startDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'targetWeightKg': targetWeightKg,
        'targetDate': targetDate.toIso8601String(),
        'startWeightKg': startWeightKg,
        'startDate': startDate.toIso8601String(),
      };

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      targetWeightKg: (json['targetWeightKg'] as num).toDouble(),
      targetDate: DateTime.parse(json['targetDate'] as String),
      startWeightKg: (json['startWeightKg'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
    );
  }
}
