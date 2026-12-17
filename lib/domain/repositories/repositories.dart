import '../entities/app_settings.dart';
import '../entities/goal.dart';
import '../entities/habit_entries.dart';
import '../entities/user_profile.dart';
import '../entities/weight_entry.dart';

/// Repository contracts (dependency inversion): the domain and presentation
/// layers depend only on these abstractions. The single implementation today
/// is local-storage backed (see lib/data); swapping in another local store
/// later requires no changes above this layer.
///
/// Reads are synchronous because the underlying local store
/// (shared_preferences) is loaded into memory at startup; writes return
/// futures that complete when the value is flushed to disk/localStorage.

abstract interface class ProfileRepository {
  UserProfile? load();
  Future<void> save(UserProfile profile);
  Future<void> clear();
}

abstract interface class WeightRepository {
  /// All entries, newest first.
  List<WeightEntry> loadAll();
  Future<void> saveAll(List<WeightEntry> entries);
}

abstract interface class GoalRepository {
  Goal? load();
  Future<void> save(Goal goal);
  Future<void> clear();
}

abstract interface class HabitRepository {
  List<WaterEntry> loadWater();
  Future<void> saveWater(List<WaterEntry> entries);
  List<ActivityEntry> loadActivity();
  Future<void> saveActivity(List<ActivityEntry> entries);
}

abstract interface class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}

/// Whole-dataset export / import / reset, used by the settings screen.
abstract interface class DataTransferRepository {
  /// Serializes every stored record into one portable JSON document.
  String exportJson();

  /// Replaces all stored data with the contents of a previous export.
  /// Throws [ImportFailure] (core/errors) on malformed input.
  Future<void> importJson(String source);

  /// Deletes every record the app has stored on this device.
  Future<void> resetAll();
}
