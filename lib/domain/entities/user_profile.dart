import '../../core/utils/unit_converter.dart';

enum Sex { female, male }

/// Standard activity multipliers used for TDEE estimation.
enum ActivityLevel {
  sedentary(1.2),
  lightlyActive(1.375),
  moderatelyActive(1.55),
  veryActive(1.725),
  athlete(1.9);

  const ActivityLevel(this.multiplier);

  /// Multiplier applied to BMR to estimate total daily energy expenditure.
  final double multiplier;
}

/// The user's body profile. Stored locally only; never leaves the device
/// except inside a user-initiated JSON export.
class UserProfile {
  const UserProfile({
    required this.heightCm,
    required this.dateOfBirth,
    required this.sex,
    required this.activityLevel,
    this.unitSystem = UnitSystem.metric,
    this.displayName = '',
  });

  final double heightCm;
  final DateTime dateOfBirth;
  final Sex sex;
  final ActivityLevel activityLevel;
  final UnitSystem unitSystem;
  final String displayName;

  int ageOn(DateTime date) {
    var age = date.year - dateOfBirth.year;
    final hadBirthday = date.month > dateOfBirth.month ||
        (date.month == dateOfBirth.month && date.day >= dateOfBirth.day);
    if (!hadBirthday) age--;
    return age;
  }

  int get age => ageOn(DateTime.now());

  UserProfile copyWith({
    double? heightCm,
    DateTime? dateOfBirth,
    Sex? sex,
    ActivityLevel? activityLevel,
    UnitSystem? unitSystem,
    String? displayName,
  }) {
    return UserProfile(
      heightCm: heightCm ?? this.heightCm,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      sex: sex ?? this.sex,
      activityLevel: activityLevel ?? this.activityLevel,
      unitSystem: unitSystem ?? this.unitSystem,
      displayName: displayName ?? this.displayName,
    );
  }

  Map<String, dynamic> toJson() => {
        'heightCm': heightCm,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'sex': sex.name,
        'activityLevel': activityLevel.name,
        'unitSystem': unitSystem.name,
        'displayName': displayName,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      heightCm: (json['heightCm'] as num).toDouble(),
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      sex: Sex.values.byName(json['sex'] as String),
      activityLevel:
          ActivityLevel.values.byName(json['activityLevel'] as String),
      unitSystem: UnitSystem.values.byName(
        json['unitSystem'] as String? ?? UnitSystem.metric.name,
      ),
      displayName: json['displayName'] as String? ?? '',
    );
  }
}
