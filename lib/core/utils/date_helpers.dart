import 'package:intl/intl.dart';

/// Date helpers. All "day" logic uses local calendar days — a weigh-in at
/// 23:30 and one at 00:30 belong to different days for streak purposes.
abstract final class DateHelpers {
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Whole calendar days from [from] to [to] (negative if [to] is earlier).
  static int daysBetween(DateTime from, DateTime to) =>
      startOfDay(to).difference(startOfDay(from)).inDays;

  static bool isToday(DateTime date) => isSameDay(date, DateTime.now());

  static bool isYesterday(DateTime date) =>
      daysBetween(date, DateTime.now()) == 1;

  /// Stable sortable key for grouping, e.g. "2026-12-17".
  static String dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  // ---- Locale-aware formatting (pass the active locale name) --------------

  static String formatDay(DateTime date, String locale) =>
      DateFormat.yMMMMd(locale).format(date);

  static String formatShortDay(DateTime date, String locale) =>
      DateFormat.MMMd(locale).format(date);

  static String formatWeekday(DateTime date, String locale) =>
      DateFormat.EEEE(locale).format(date);

  static String formatTime(DateTime date, String locale) =>
      DateFormat.jm(locale).format(date);

  static String formatDayAndTime(DateTime date, String locale) =>
      '${formatShortDay(date, locale)} · ${formatTime(date, locale)}';
}
