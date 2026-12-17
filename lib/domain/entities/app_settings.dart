import 'package:flutter/material.dart' show ThemeMode;

import '../../core/constants/app_constants.dart';

/// One configurable daily reminder time. Users can define several
/// (e.g. 07:00 weigh-in, 13:00 water, 20:00 evening log).
class ReminderTime {
  const ReminderTime({
    required this.id,
    required this.hour,
    required this.minute,
    this.enabled = true,
    this.label = '',
  });

  final String id;
  final int hour; // 0–23, local time
  final int minute; // 0–59
  final bool enabled;
  final String label;

  ReminderTime copyWith({
    int? hour,
    int? minute,
    bool? enabled,
    String? label,
  }) {
    return ReminderTime(
      id: id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
        'label': label,
      };

  factory ReminderTime.fromJson(Map<String, dynamic> json) {
    return ReminderTime(
      id: json['id'] as String,
      hour: (json['hour'] as num).toInt(),
      minute: (json['minute'] as num).toInt(),
      enabled: json['enabled'] as bool? ?? true,
      label: json['label'] as String? ?? '',
    );
  }
}

/// App-level preferences persisted alongside the health data.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.themeId = AppConstants.defaultThemeId,
    this.reminders = const [],
    this.notificationsEnabled = false,
    this.waterGoalMl = AppConstants.defaultWaterGoalMl,
    this.stepGoal = AppConstants.defaultStepGoal,
    this.localeCode,
    this.animationsEnabled = true,
  });

  final ThemeMode themeMode;

  /// Selected color theme id (see AppThemes in core/theme).
  /// Independent of [themeMode]: any theme works in light, dark,
  /// or system mode.
  final String themeId;
  final List<ReminderTime> reminders;
  final bool notificationsEnabled;
  final int waterGoalMl;
  final int stepGoal;

  /// BCP-47 language code override (e.g. 'en', 'ta'); null = follow system.
  final String? localeCode;

  /// Motivational animations (celebrations, count-ups, confetti).
  /// Default on; turning it off collapses all motion to instant or
  /// fade-only, exactly like the platform reduced-motion setting.
  final bool animationsEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? themeId,
    List<ReminderTime>? reminders,
    bool? notificationsEnabled,
    int? waterGoalMl,
    int? stepGoal,
    String? localeCode,
    bool clearLocale = false,
    bool? animationsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      themeId: themeId ?? this.themeId,
      reminders: reminders ?? this.reminders,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      stepGoal: stepGoal ?? this.stepGoal,
      localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'themeId': themeId,
        'reminders': reminders.map((r) => r.toJson()).toList(),
        'notificationsEnabled': notificationsEnabled,
        'waterGoalMl': waterGoalMl,
        'stepGoal': stepGoal,
        'localeCode': localeCode,
        'animationsEnabled': animationsEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.byName(
        json['themeMode'] as String? ?? ThemeMode.system.name,
      ),
      // Absent in data saved before themes existed → default theme.
      themeId: json['themeId'] as String? ?? AppConstants.defaultThemeId,
      reminders: ((json['reminders'] as List<dynamic>?) ?? const [])
          .map((e) => ReminderTime.fromJson(e as Map<String, dynamic>))
          .toList(),
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
      waterGoalMl: (json['waterGoalMl'] as num?)?.toInt() ??
          AppConstants.defaultWaterGoalMl,
      stepGoal:
          (json['stepGoal'] as num?)?.toInt() ?? AppConstants.defaultStepGoal,
      localeCode: json['localeCode'] as String?,
      // Absent in data saved before the setting existed → on.
      animationsEnabled: json['animationsEnabled'] as bool? ?? true,
    );
  }
}
