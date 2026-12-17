/// App-wide constants: storage keys, defaults, and safety bounds.
abstract final class AppConstants {
  static const String appName = 'Weight Manager';

  // Local-storage keys (shared_preferences / web localStorage)
  static const String keyProfile = 'wm.profile.v1';
  static const String keyWeightEntries = 'wm.weight_entries.v1';
  static const String keyGoal = 'wm.goal.v1';
  static const String keyWaterEntries = 'wm.water_entries.v1';
  static const String keyActivityEntries = 'wm.activity_entries.v1';
  static const String keySettings = 'wm.settings.v1';

  static const List<String> allStorageKeys = [
    keyProfile,
    keyWeightEntries,
    keyGoal,
    keyWaterEntries,
    keyActivityEntries,
    keySettings,
  ];

  // Export file identification
  static const String exportFormatId = 'weight-management-app/export';
  static const int exportFormatVersion = 1;

  // Defaults
  static const int defaultWaterGoalMl = 2000;
  static const int defaultStepGoal = 8000;
  static const int waterGlassMl = 250;

  /// Default color theme id (see AppThemes in core/theme). The
  /// domain layer stores only the id string, like the locale code.
  static const String defaultThemeId = 'forest';

  // Safe weight-change guidance (kg per week), per WHO/NHS-style guidance.
  static const double safeMinWeeklyChangeKg = 0.25;
  static const double safeMaxWeeklyChangeKg = 1.0;

  // Input sanity bounds
  static const double minWeightKg = 20;
  static const double maxWeightKg = 500;
  static const double minHeightCm = 80;
  static const double maxHeightCm = 260;
}
