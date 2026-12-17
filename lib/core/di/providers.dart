import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local_storage_datasource.dart';
import '../../data/repositories/local_repositories.dart';
import '../../data/services/local_reminder_scheduler.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/habit_entries.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/weight_entry.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/services/reminder_scheduler.dart';
import '../utils/id_generator.dart';
import '../utils/unit_converter.dart';

// ---------------------------------------------------------------------------
// Infrastructure providers (dependency injection root)
// ---------------------------------------------------------------------------

/// Overridden in main() with the instance loaded at startup.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);

final localStorageProvider = Provider<LocalStorageDataSource>(
  (ref) => LocalStorageDataSource(ref.watch(sharedPreferencesProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => LocalProfileRepository(ref.watch(localStorageProvider)),
);

final weightRepositoryProvider = Provider<WeightRepository>(
  (ref) => LocalWeightRepository(ref.watch(localStorageProvider)),
);

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => LocalGoalRepository(ref.watch(localStorageProvider)),
);

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => LocalHabitRepository(ref.watch(localStorageProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(ref.watch(localStorageProvider)),
);

final dataTransferRepositoryProvider = Provider<DataTransferRepository>(
  (ref) => LocalDataTransferRepository(
    ref.watch(localStorageProvider),
    profile: ref.watch(profileRepositoryProvider),
    weights: ref.watch(weightRepositoryProvider),
    goal: ref.watch(goalRepositoryProvider),
    habits: ref.watch(habitRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
  ),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalReminderScheduler(),
);

// ---------------------------------------------------------------------------
// State notifiers — each owns one aggregate, persists on every mutation.
// ---------------------------------------------------------------------------

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> update(AppSettings settings) async {
    state = settings;
    await ref.read(settingsRepositoryProvider).save(settings);
    await _syncReminders(settings);
  }

  Future<void> _syncReminders(AppSettings settings) async {
    final scheduler = ref.read(reminderSchedulerProvider);
    if (settings.notificationsEnabled) {
      await scheduler.reschedule(settings.reminders);
    } else {
      await scheduler.cancelAll();
    }
  }

  /// Reloads from storage (after import / reset).
  void reload() => state = ref.read(settingsRepositoryProvider).load();
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class ProfileNotifier extends Notifier<UserProfile?> {
  @override
  UserProfile? build() => ref.watch(profileRepositoryProvider).load();

  Future<void> save(UserProfile profile) async {
    state = profile;
    await ref.read(profileRepositoryProvider).save(profile);
  }

  void reload() => state = ref.read(profileRepositoryProvider).load();
}

final profileProvider =
    NotifierProvider<ProfileNotifier, UserProfile?>(ProfileNotifier.new);

class WeightEntriesNotifier extends Notifier<List<WeightEntry>> {
  @override
  List<WeightEntry> build() => ref.watch(weightRepositoryProvider).loadAll();

  Future<void> add({
    required double weightKg,
    required DateTime recordedAt,
    required TimeSlot slot,
    String note = '',
  }) async {
    final entry = WeightEntry(
      id: IdGenerator.next(),
      weightKg: weightKg,
      recordedAt: recordedAt,
      slot: slot,
      note: note,
    );
    await _replace([...state, entry]);
  }

  Future<void> updateEntry(WeightEntry updated) async {
    await _replace([
      for (final entry in state)
        if (entry.id == updated.id) updated else entry,
    ]);
  }

  Future<void> delete(String id) async {
    await _replace(state.where((e) => e.id != id).toList());
  }

  Future<void> _replace(List<WeightEntry> entries) async {
    final sorted = [...entries]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    state = sorted;
    await ref.read(weightRepositoryProvider).saveAll(sorted);
  }

  void reload() => state = ref.read(weightRepositoryProvider).loadAll();
}

final weightEntriesProvider =
    NotifierProvider<WeightEntriesNotifier, List<WeightEntry>>(
  WeightEntriesNotifier.new,
);

class GoalNotifier extends Notifier<Goal?> {
  @override
  Goal? build() => ref.watch(goalRepositoryProvider).load();

  Future<void> save(Goal goal) async {
    state = goal;
    await ref.read(goalRepositoryProvider).save(goal);
  }

  Future<void> clear() async {
    state = null;
    await ref.read(goalRepositoryProvider).clear();
  }

  void reload() => state = ref.read(goalRepositoryProvider).load();
}

final goalProvider =
    NotifierProvider<GoalNotifier, Goal?>(GoalNotifier.new);

class WaterEntriesNotifier extends Notifier<List<WaterEntry>> {
  @override
  List<WaterEntry> build() => ref.watch(habitRepositoryProvider).loadWater();

  Future<void> add(int amountMl, {DateTime? at}) async {
    final entry = WaterEntry(
      id: IdGenerator.next(),
      amountMl: amountMl,
      recordedAt: at ?? DateTime.now(),
    );
    final updated = [entry, ...state];
    state = updated;
    await ref.read(habitRepositoryProvider).saveWater(updated);
  }

  Future<void> delete(String id) async {
    final updated = state.where((e) => e.id != id).toList();
    state = updated;
    await ref.read(habitRepositoryProvider).saveWater(updated);
  }

  void reload() => state = ref.read(habitRepositoryProvider).loadWater();
}

final waterEntriesProvider =
    NotifierProvider<WaterEntriesNotifier, List<WaterEntry>>(
  WaterEntriesNotifier.new,
);

class ActivityEntriesNotifier extends Notifier<List<ActivityEntry>> {
  @override
  List<ActivityEntry> build() =>
      ref.watch(habitRepositoryProvider).loadActivity();

  Future<void> add({
    required int steps,
    required int activeMinutes,
    String label = '',
    DateTime? at,
  }) async {
    final entry = ActivityEntry(
      id: IdGenerator.next(),
      recordedAt: at ?? DateTime.now(),
      steps: steps,
      activeMinutes: activeMinutes,
      label: label,
    );
    final updated = [entry, ...state];
    state = updated;
    await ref.read(habitRepositoryProvider).saveActivity(updated);
  }

  Future<void> delete(String id) async {
    final updated = state.where((e) => e.id != id).toList();
    state = updated;
    await ref.read(habitRepositoryProvider).saveActivity(updated);
  }

  void reload() => state = ref.read(habitRepositoryProvider).loadActivity();
}

final activityEntriesProvider =
    NotifierProvider<ActivityEntriesNotifier, List<ActivityEntry>>(
  ActivityEntriesNotifier.new,
);

// ---------------------------------------------------------------------------
// Derived providers
// ---------------------------------------------------------------------------

/// Active unit system (from the profile; metric until setup is done).
final unitSystemProvider = Provider<UnitSystem>(
  (ref) => ref.watch(profileProvider)?.unitSystem ?? UnitSystem.metric,
);

/// Most recent weigh-in in kg, or null when nothing is logged yet.
final latestWeightKgProvider = Provider<double?>((ref) {
  final entries = ref.watch(weightEntriesProvider);
  return entries.isEmpty ? null : entries.first.weightKg;
});
