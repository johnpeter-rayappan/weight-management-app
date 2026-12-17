import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/habit_entries.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/weight_entry.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/local_storage_datasource.dart';

/// Local-storage implementations of every repository contract.
/// One class per aggregate keeps responsibilities separate (SRP) while
/// sharing the single [LocalStorageDataSource].

class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._storage);
  final LocalStorageDataSource _storage;

  @override
  UserProfile? load() {
    final json = _storage.readObject(AppConstants.keyProfile);
    return json == null ? null : UserProfile.fromJson(json);
  }

  @override
  Future<void> save(UserProfile profile) =>
      _storage.writeJson(AppConstants.keyProfile, profile.toJson());

  @override
  Future<void> clear() => _storage.remove(AppConstants.keyProfile);
}

class LocalWeightRepository implements WeightRepository {
  LocalWeightRepository(this._storage);
  final LocalStorageDataSource _storage;

  @override
  List<WeightEntry> loadAll() {
    final entries = _storage
        .readObjectList(AppConstants.keyWeightEntries)
        .map(WeightEntry.fromJson)
        .toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return entries;
  }

  @override
  Future<void> saveAll(List<WeightEntry> entries) => _storage.writeJson(
        AppConstants.keyWeightEntries,
        entries.map((e) => e.toJson()).toList(),
      );
}

class LocalGoalRepository implements GoalRepository {
  LocalGoalRepository(this._storage);
  final LocalStorageDataSource _storage;

  @override
  Goal? load() {
    final json = _storage.readObject(AppConstants.keyGoal);
    return json == null ? null : Goal.fromJson(json);
  }

  @override
  Future<void> save(Goal goal) =>
      _storage.writeJson(AppConstants.keyGoal, goal.toJson());

  @override
  Future<void> clear() => _storage.remove(AppConstants.keyGoal);
}

class LocalHabitRepository implements HabitRepository {
  LocalHabitRepository(this._storage);
  final LocalStorageDataSource _storage;

  @override
  List<WaterEntry> loadWater() => _storage
      .readObjectList(AppConstants.keyWaterEntries)
      .map(WaterEntry.fromJson)
      .toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  @override
  Future<void> saveWater(List<WaterEntry> entries) => _storage.writeJson(
        AppConstants.keyWaterEntries,
        entries.map((e) => e.toJson()).toList(),
      );

  @override
  List<ActivityEntry> loadActivity() => _storage
      .readObjectList(AppConstants.keyActivityEntries)
      .map(ActivityEntry.fromJson)
      .toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  @override
  Future<void> saveActivity(List<ActivityEntry> entries) => _storage.writeJson(
        AppConstants.keyActivityEntries,
        entries.map((e) => e.toJson()).toList(),
      );
}

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._storage);
  final LocalStorageDataSource _storage;

  @override
  AppSettings load() {
    final json = _storage.readObject(AppConstants.keySettings);
    return json == null ? const AppSettings() : AppSettings.fromJson(json);
  }

  @override
  Future<void> save(AppSettings settings) =>
      _storage.writeJson(AppConstants.keySettings, settings.toJson());
}

/// Export / import / reset across all aggregates. The export document is
/// versioned and self-describing so future app versions can migrate it.
class LocalDataTransferRepository implements DataTransferRepository {
  LocalDataTransferRepository(
    this._storage, {
    required ProfileRepository profile,
    required WeightRepository weights,
    required GoalRepository goal,
    required HabitRepository habits,
    required SettingsRepository settings,
  })  : _profile = profile,
        _weights = weights,
        _goal = goal,
        _habits = habits,
        _settings = settings;

  final LocalStorageDataSource _storage;
  final ProfileRepository _profile;
  final WeightRepository _weights;
  final GoalRepository _goal;
  final HabitRepository _habits;
  final SettingsRepository _settings;

  @override
  String exportJson() {
    final document = <String, dynamic>{
      'format': AppConstants.exportFormatId,
      'version': AppConstants.exportFormatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': _profile.load()?.toJson(),
      'weightEntries': _weights.loadAll().map((e) => e.toJson()).toList(),
      'goal': _goal.load()?.toJson(),
      'waterEntries': _habits.loadWater().map((e) => e.toJson()).toList(),
      'activityEntries':
          _habits.loadActivity().map((e) => e.toJson()).toList(),
      'settings': _settings.load().toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(document);
  }

  @override
  Future<void> importJson(String source) async {
    final Map<String, dynamic> document;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) {
        throw const ImportFailure('File does not contain a JSON object.');
      }
      document = decoded;
    } on FormatException {
      throw const ImportFailure('File is not valid JSON.');
    }

    if (document['format'] != AppConstants.exportFormatId) {
      throw const ImportFailure(
        'This file was not exported by Weight Manager.',
      );
    }

    try {
      final profileJson = document['profile'] as Map<String, dynamic>?;
      if (profileJson != null) {
        await _profile.save(UserProfile.fromJson(profileJson));
      } else {
        await _profile.clear();
      }

      await _weights.saveAll(
        _listOf(document, 'weightEntries').map(WeightEntry.fromJson).toList(),
      );

      final goalJson = document['goal'] as Map<String, dynamic>?;
      if (goalJson != null) {
        await _goal.save(Goal.fromJson(goalJson));
      } else {
        await _goal.clear();
      }

      await _habits.saveWater(
        _listOf(document, 'waterEntries').map(WaterEntry.fromJson).toList(),
      );
      await _habits.saveActivity(
        _listOf(document, 'activityEntries')
            .map(ActivityEntry.fromJson)
            .toList(),
      );

      final settingsJson = document['settings'] as Map<String, dynamic>?;
      if (settingsJson != null) {
        await _settings.save(AppSettings.fromJson(settingsJson));
      }
    } on ImportFailure {
      rethrow;
    } catch (e) {
      throw ImportFailure('Import failed: $e');
    }
  }

  List<Map<String, dynamic>> _listOf(
    Map<String, dynamic> document,
    String key,
  ) {
    final value = document[key];
    if (value == null) return const [];
    if (value is! List) {
      throw ImportFailure('Field "$key" must be a list.');
    }
    return value.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Future<void> resetAll() async {
    for (final key in AppConstants.allStorageKeys) {
      await _storage.remove(key);
    }
  }
}
