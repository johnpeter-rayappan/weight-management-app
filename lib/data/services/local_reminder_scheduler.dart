import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/app_settings.dart';
import '../../domain/services/reminder_scheduler.dart';

/// flutter_local_notifications implementation of [ReminderScheduler].
///
/// Native platforms (Android/iOS/macOS/Windows/Linux) get real daily local
/// notifications. On web every method is a no-op and [isSupported] is false,
/// so the UI can explain that reminders need the installed app.
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  bool get isSupported => !kIsWeb;

  @override
  Future<void> initialize() async {
    if (!isSupported || _initialized) return;
    tz_data.initializeTimeZones();
    await _setLocalTimeZone();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // Do NOT request permission here: initialize() runs at app start,
      // and a permission prompt before the first frame is hostile UX.
      // Permission is requested from Settings when the user enables
      // reminders (see requestPermission()).
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      linux: LinuxInitializationSettings(defaultActionName: 'Open'),
      windows: WindowsInitializationSettings(
        appName: 'Weight Manager',
        appUserModelId: 'com.example.weight_management_app',
        guid: '8f2c1a4e-3b7d-4e5f-9a1c-2d6b8e0f4a5c',
      ),
    );
    try {
      await _plugin.initialize(settings);
    } catch (e) {
      // Notifications must never take the app down with them: if the
      // plugin fails to initialize on some platform, the app still
      // opens and every other feature works.
      debugPrint('Reminder notifications unavailable: $e');
    }
    _initialized = true;
  }

  /// Points the timezone database at the device's IANA zone. Without
  /// this, tz.local is UTC and daily reminders fire offset by the
  /// user's UTC difference. Falls back silently (UTC) if the zone
  /// cannot be resolved — reminders still fire, just offset.
  Future<void> _setLocalTimeZone() async {
    try {
      final timeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
    } catch (e) {
      debugPrint('Could not resolve local time zone: $e');
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    }
    final macos = _plugin.resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin>();
    if (macos != null) {
      return await macos.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true; // Desktop platforms need no runtime permission.
  }

  @override
  Future<void> reschedule(List<ReminderTime> reminders) async {
    if (!isSupported) return;
    await initialize();
    await _plugin.cancelAll();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminders',
        'Daily reminders',
        channelDescription: 'Weigh-in and habit reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
      linux: LinuxNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );

    var id = 0;
    for (final reminder in reminders.where((r) => r.enabled)) {
      await _plugin.zonedSchedule(
        id++,
        'Weight Manager',
        reminder.label.isEmpty
            ? 'Time for your weigh-in. You\'ve got this!'
            : reminder.label,
        _nextInstanceOf(reminder.hour, reminder.minute),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!isSupported) return;
    await initialize();
    await _plugin.cancelAll();
  }

  /// Next local occurrence of [hour]:[minute] (today if still ahead,
  /// otherwise tomorrow). Repeats daily via DateTimeComponents.time.
  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
