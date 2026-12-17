/// A single water-intake log (stored in millilitres).
class WaterEntry {
  const WaterEntry({
    required this.id,
    required this.amountMl,
    required this.recordedAt,
  });

  final String id;
  final int amountMl;
  final DateTime recordedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amountMl': amountMl,
        'recordedAt': recordedAt.toIso8601String(),
      };

  factory WaterEntry.fromJson(Map<String, dynamic> json) {
    return WaterEntry(
      id: json['id'] as String,
      amountMl: (json['amountMl'] as num).toInt(),
      recordedAt: DateTime.parse(json['recordedAt'] as String),
    );
  }
}

/// A simple daily activity log: steps and/or active minutes.
class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.recordedAt,
    this.steps = 0,
    this.activeMinutes = 0,
    this.label = '',
  });

  final String id;
  final DateTime recordedAt;
  final int steps;
  final int activeMinutes;

  /// Optional free-text label, e.g. "Morning walk", "Cycling".
  final String label;

  ActivityEntry copyWith({
    DateTime? recordedAt,
    int? steps,
    int? activeMinutes,
    String? label,
  }) {
    return ActivityEntry(
      id: id,
      recordedAt: recordedAt ?? this.recordedAt,
      steps: steps ?? this.steps,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'recordedAt': recordedAt.toIso8601String(),
        'steps': steps,
        'activeMinutes': activeMinutes,
        'label': label,
      };

  factory ActivityEntry.fromJson(Map<String, dynamic> json) {
    return ActivityEntry(
      id: json['id'] as String,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
      steps: (json['steps'] as num?)?.toInt() ?? 0,
      activeMinutes: (json['activeMinutes'] as num?)?.toInt() ?? 0,
      label: json['label'] as String? ?? '',
    );
  }
}
