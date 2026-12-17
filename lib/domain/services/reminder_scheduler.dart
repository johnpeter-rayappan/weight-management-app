import '../entities/app_settings.dart';

/// Contract for scheduling daily reminder notifications.
/// Implemented with flutter_local_notifications on native platforms;
/// on web it is a graceful no-op (browsers cannot reliably schedule
/// background notifications without a push server, which this app
/// deliberately does not have).
abstract interface class ReminderScheduler {
  /// Whether reminders can actually fire on this platform.
  bool get isSupported;

  /// One-time initialization. Safe to call on every platform.
  Future<void> initialize();

  /// Requests OS notification permission. Returns true when granted
  /// (or when the platform needs no permission).
  Future<bool> requestPermission();

  /// Cancels all previously scheduled reminders and schedules one daily
  /// notification per enabled [ReminderTime].
  Future<void> reschedule(List<ReminderTime> reminders);

  Future<void> cancelAll();
}
