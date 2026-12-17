/// Which part of the day a weigh-in belongs to. Users may log at multiple
/// timings per day; the slot makes same-day entries easy to compare
/// (morning weight vs. evening weight, for example).
enum TimeSlot {
  morning,
  afternoon,
  evening,
  night,
  custom;

  /// Sensible default slot for a given local time.
  static TimeSlot fromTime(DateTime time) {
    final hour = time.hour;
    if (hour >= 4 && hour < 11) return TimeSlot.morning;
    if (hour >= 11 && hour < 16) return TimeSlot.afternoon;
    if (hour >= 16 && hour < 21) return TimeSlot.evening;
    return TimeSlot.night;
  }
}

/// A single weigh-in. Weight is always stored in kilograms.
class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.weightKg,
    required this.recordedAt,
    required this.slot,
    this.note = '',
  });

  final String id;
  final double weightKg;
  final DateTime recordedAt;
  final TimeSlot slot;
  final String note;

  WeightEntry copyWith({
    double? weightKg,
    DateTime? recordedAt,
    TimeSlot? slot,
    String? note,
  }) {
    return WeightEntry(
      id: id,
      weightKg: weightKg ?? this.weightKg,
      recordedAt: recordedAt ?? this.recordedAt,
      slot: slot ?? this.slot,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'weightKg': weightKg,
        'recordedAt': recordedAt.toIso8601String(),
        'slot': slot.name,
        'note': note,
      };

  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry(
      id: json['id'] as String,
      weightKg: (json['weightKg'] as num).toDouble(),
      recordedAt: DateTime.parse(json['recordedAt'] as String),
      slot: TimeSlot.values.byName(json['slot'] as String? ?? 'custom'),
      note: json['note'] as String? ?? '',
    );
  }
}
