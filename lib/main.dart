import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/providers.dart';
import 'data/datasources/local_storage_datasource.dart';
import 'data/repositories/local_repositories.dart';
import 'data/services/local_reminder_scheduler.dart';

/// Entry point. Loads local storage before the first frame so the
/// dashboard renders instantly with real data — no splash gate, no
/// account check, nothing to sign into.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  // Prepare local notifications (no-op on web). Reminders are (re)scheduled
  // whenever settings change; scheduling here too covers reinstalls where
  // the OS dropped them.
  final scheduler = LocalReminderScheduler();
  await scheduler.initialize();
  // Re-assert the schedule on every launch: covers reinstalls, OS
  // updates and DST changes that can drop or shift pending alarms.
  // Guarded so a notifications failure can never block app start.
  try {
    final settings =
        LocalSettingsRepository(LocalStorageDataSource(preferences)).load();
    if (settings.notificationsEnabled) {
      await scheduler.reschedule(settings.reminders);
    }
  } catch (_) {
    // Reminders are best-effort; the app must always open.
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
      child: const WeightApp(),
    ),
  );
}
