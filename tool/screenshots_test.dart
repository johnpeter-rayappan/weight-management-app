/// Screenshot harness for the documentation.
///
/// Renders the real app screens to PNG files in `docs/screenshots/`
/// at phone size (390x844 logical, 2x pixels), seeded with realistic
/// sample data so every screen looks alive.
///
/// This file deliberately lives in `tool/`, not `test/`, so the normal
/// `flutter test` run (and CI) never executes it. Regenerate the
/// screenshots explicitly with:
///
///     flutter test tool/screenshots_test.dart
///
/// Sample data is generated relative to "today", so streaks, charts
/// and goals always look current whenever the shots are regenerated.
/// Real Roboto + MaterialIcons fonts are loaded from the Flutter SDK
/// cache so text and icons render properly instead of test boxes.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weight_management_app/core/constants/app_constants.dart';
import 'package:weight_management_app/core/di/providers.dart';
import 'package:weight_management_app/core/theme/app_theme.dart';
import 'package:weight_management_app/core/theme/app_themes.dart';
import 'package:weight_management_app/core/theme/motion.dart';
import 'package:weight_management_app/domain/entities/app_settings.dart';
import 'package:weight_management_app/domain/entities/goal.dart';
import 'package:weight_management_app/domain/entities/habit_entries.dart';
import 'package:weight_management_app/domain/entities/user_profile.dart';
import 'package:weight_management_app/domain/entities/weight_entry.dart';
import 'package:weight_management_app/domain/services/reminder_scheduler.dart';
import 'package:weight_management_app/features/settings/presentation/settings_page.dart';
import 'package:weight_management_app/l10n/app_localizations.dart';
import 'package:weight_management_app/shared/widgets/templates/app_shell.dart';

/// No-op scheduler so settings interactions never touch the
/// notifications plugin.
class _FakeReminderScheduler implements ReminderScheduler {
  @override
  bool get isSupported => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> reschedule(List<ReminderTime> reminders) async {}

  @override
  Future<void> cancelAll() async {}
}

final _boundaryKey = GlobalKey();

/// Loads real fonts from the Flutter SDK cache. Without this the test
/// renderer falls back to a placeholder font (boxes for text/icons).
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) {
    debugPrint('FLUTTER_ROOT not set — screenshots will use fallback font.');
    return;
  }
  final fontsDir = '$root/bin/cache/artifacts/material_fonts';

  Future<ByteData> bytesOf(String name) async {
    final bytes = await File('$fontsDir/$name').readAsBytes();
    return ByteData.sublistView(bytes);
  }

  final roboto = FontLoader('Roboto');
  for (final name in const [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Light.ttf',
    'Roboto-Italic.ttf',
  ]) {
    roboto.addFont(bytesOf(name));
  }
  await roboto.load();

  final icons = FontLoader('MaterialIcons');
  icons.addFont(bytesOf('MaterialIcons-Regular.otf'));
  await icons.load();
}

/// Deterministic sample data: six weeks of daily weigh-ins trending
/// from 84.6 kg down to 79.4 kg (today), a goal 54% complete, water
/// and activity habits, reminders — every screen fully populated.
Map<String, Object> _sampleData({
  String themeId = 'forest',
  ThemeMode themeMode = ThemeMode.light,
  bool animationsEnabled = false,
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  const days = 42; // six weeks, index 41 is today

  double round1(double value) => (value * 10).round() / 10;

  // Deterministic pseudo-noise in [-0.5, 0.5] so shots are stable.
  double noise(int i) => (((i * 2654435761) >> 8) % 100) / 100 - 0.5;

  double morningWeight(int i) {
    if (i == 0) return 84.6;
    if (i == days - 1) return 79.4;
    final progress = math.pow(i / (days - 1), 0.92).toDouble();
    return round1(84.6 - 5.2 * progress + noise(i) * 0.55);
  }

  const notes = <int, String>{
    20: 'Light dinner yesterday',
    35: 'Felt strong today',
    40: 'After a long walk',
  };

  final weights = <WeightEntry>[];
  for (var i = 0; i < days; i++) {
    final day = today.subtract(Duration(days: days - 1 - i));
    final morning = morningWeight(i);
    weights.add(
      WeightEntry(
        id: 'w$i',
        weightKg: morning,
        recordedAt: DateTime(day.year, day.month, day.day, 7, 5),
        slot: TimeSlot.morning,
        note: notes[i] ?? '',
      ),
    );
    // A second, evening weigh-in every third day (multi-timing logs).
    if (i % 3 == 1 && i != days - 1) {
      weights.add(
        WeightEntry(
          id: 'we$i',
          weightKg: round1(morning + 0.5),
          recordedAt: DateTime(day.year, day.month, day.day, 20, 15),
          slot: TimeSlot.evening,
        ),
      );
    }
  }

  final water = <WaterEntry>[];
  for (var d = 13; d >= 0; d--) {
    final day = today.subtract(Duration(days: d));
    final glasses = d == 0 ? 6 : 5 + (d % 4);
    for (var g = 0; g < glasses; g++) {
      water.add(
        WaterEntry(
          id: 'wa-$d-$g',
          amountMl: AppConstants.waterGlassMl,
          recordedAt: DateTime(day.year, day.month, day.day, 7 + g * 2, 30),
        ),
      );
    }
  }

  const activityLabels = [
    'Morning walk',
    'Cycling',
    'Evening walk',
    'Yoga',
    '',
  ];
  final activity = <ActivityEntry>[
    for (var d = 13; d >= 1; d--)
      ActivityEntry(
        id: 'a$d',
        recordedAt: today
            .subtract(Duration(days: d))
            .add(const Duration(hours: 7, minutes: 30)),
        steps: 4500 + ((d * 1377) % 6500),
        activeMinutes: 20 + ((d * 7) % 40),
        label: activityLabels[d % activityLabels.length],
      ),
    ActivityEntry(
      id: 'a0',
      recordedAt: today.add(const Duration(hours: 7, minutes: 30)),
      steps: 6420,
      activeMinutes: 35,
      label: 'Morning walk',
    ),
  ];

  final profile = UserProfile(
    heightCm: 172,
    dateOfBirth: DateTime(1990, 5, 15),
    sex: Sex.male,
    activityLevel: ActivityLevel.moderatelyActive,
    displayName: 'Alex',
  );

  final goal = Goal(
    targetWeightKg: 75,
    targetDate: today.add(const Duration(days: 56)),
    startWeightKg: 84.6,
    startDate: today.subtract(const Duration(days: days - 1)),
  );

  final settings = AppSettings(
    themeMode: themeMode,
    themeId: themeId,
    reminders: const [
      ReminderTime(id: 'r1', hour: 7, minute: 0, label: 'Morning weigh-in'),
      ReminderTime(id: 'r2', hour: 20, minute: 0, label: 'Evening log'),
    ],
    notificationsEnabled: true,
    localeCode: 'en',
    animationsEnabled: animationsEnabled,
  );

  String encodeList(List<Map<String, dynamic>> items) => jsonEncode(items);

  return {
    AppConstants.keyProfile: jsonEncode(profile.toJson()),
    AppConstants.keyWeightEntries:
        encodeList(weights.map((e) => e.toJson()).toList()),
    AppConstants.keyGoal: jsonEncode(goal.toJson()),
    AppConstants.keyWaterEntries:
        encodeList(water.map((e) => e.toJson()).toList()),
    AppConstants.keyActivityEntries:
        encodeList(activity.map((e) => e.toJson()).toList()),
    AppConstants.keySettings: jsonEncode(settings.toJson()),
  };
}

/// Gives component-theme text styles an explicit font family.
///
/// The app's type scale intentionally leaves fontFamily unset so each
/// platform uses its native font. ThemeData merges that scale over
/// the framework defaults (which carry Roboto), so textTheme styles
/// render fine in tests — but component themes (AppBar, ListTile,
/// SegmentedButton, chips, tooltips) hold raw type-scale styles with
/// no family, and the test engine draws those with its placeholder
/// font (black boxes). Patching the family here — harness only, the
/// app itself is untouched — makes screenshots render like a device.
ThemeData _withRoboto(ThemeData theme) {
  TextStyle? roboto(TextStyle? style) =>
      style?.copyWith(fontFamily: 'Roboto');
  final segmentedStyle = theme.segmentedButtonTheme.style;
  return theme.copyWith(
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: roboto(theme.appBarTheme.titleTextStyle),
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: roboto(theme.listTileTheme.titleTextStyle),
      subtitleTextStyle: roboto(theme.listTileTheme.subtitleTextStyle),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: segmentedStyle?.copyWith(
        textStyle: WidgetStatePropertyAll(
          roboto(segmentedStyle.textStyle?.resolve(const {})),
        ),
      ),
    ),
    chipTheme: theme.chipTheme.copyWith(
      labelStyle: roboto(theme.chipTheme.labelStyle),
    ),
    tooltipTheme: theme.tooltipTheme.copyWith(
      textStyle: roboto(theme.tooltipTheme.textStyle),
    ),
    navigationBarTheme: theme.navigationBarTheme.copyWith(
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) =>
            roboto(theme.navigationBarTheme.labelTextStyle?.resolve(states))!,
      ),
    ),
    navigationRailTheme: theme.navigationRailTheme.copyWith(
      selectedLabelTextStyle:
          roboto(theme.navigationRailTheme.selectedLabelTextStyle),
      unselectedLabelTextStyle:
          roboto(theme.navigationRailTheme.unselectedLabelTextStyle),
    ),
  );
}

/// Pumps the real app at phone size (390x844 logical @2x) with the
/// sample data, wrapped in a [RepaintBoundary] for capture.
///
/// This mirrors `WeightApp` (lib/app.dart) instead of pumping it
/// directly, solely so [_withRoboto] can patch component-theme font
/// families for the test renderer. Keep the wiring in sync with
/// app.dart: same themes, delegates, MotionScope and shell.
Future<void> _pumpApp(
  WidgetTester tester, {
  String themeId = 'forest',
  ThemeMode themeMode = ThemeMode.light,
  bool animationsEnabled = false,
}) async {
  // The automated test binding disables shadow blur for
  // deterministic goldens, which draws solid black outlines around
  // elevated surfaces (e.g. the FAB). Screenshots should look like a
  // device, so re-enable blur while pumping/capturing; _capture
  // restores the binding's invariant before the test ends.
  debugDisableShadows = false;
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  // This file is a test (run via `flutter test`), but the analyzer
  // only recognizes test/ as a test directory.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(
    _sampleData(
      themeId: themeId,
      themeMode: themeMode,
      animationsEnabled: animationsEnabled,
    ),
  );
  final preferences = await SharedPreferences.getInstance();
  final definition = AppThemes.byId(themeId);

  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundaryKey,
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          reminderSchedulerProvider.overrideWithValue(
            _FakeReminderScheduler(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _withRoboto(AppTheme.light(definition)),
          darkTheme: _withRoboto(AppTheme.dark(definition)),
          themeMode: themeMode,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MotionScope(
            animationsEnabled: animationsEnabled,
            child: child ?? const SizedBox.shrink(),
          ),
          home: const AppShell(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Writes the current frame to `docs/screenshots/<name>.png` (780x1688).
Future<void> _capture(WidgetTester tester, String name) async {
  final boundary = _boundaryKey.currentContext!.findRenderObject()!
      as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('docs/screenshots/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(byteData!.buffer.asUint8List());
    debugPrint('Wrote ${file.path} (${await file.length()} bytes)');
  });
  debugDisableShadows = true;
}

Future<void> _goTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('01 dashboard', (tester) async {
    await _pumpApp(tester);
    await _capture(tester, '01-dashboard');
  });

  testWidgets('02 log', (tester) async {
    await _pumpApp(tester);
    await _goTab(tester, 'Log');
    await _capture(tester, '02-log');
  });

  testWidgets('03 trends', (tester) async {
    await _pumpApp(tester);
    await _goTab(tester, 'Trends');
    await _capture(tester, '03-trends');
  });

  testWidgets('04 goals', (tester) async {
    await _pumpApp(tester);
    await _goTab(tester, 'Goals');
    await _capture(tester, '04-goals');
  });

  testWidgets('05 themes', (tester) async {
    await _pumpApp(tester);
    await _goTab(tester, 'Settings');
    await _capture(tester, '05-themes');
  });

  testWidgets('06 settings', (tester) async {
    await _pumpApp(tester);
    await _goTab(tester, 'Settings');
    await tester.scrollUntilVisible(
      find.text('Daily reminders'),
      400,
      scrollable: find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await _capture(tester, '06-settings');
  });

  testWidgets('07 celebration', (tester) async {
    await _pumpApp(tester, animationsEnabled: true);
    await tester.enterText(find.byType(TextField).first, '79.2');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    // Drop the text-field focus so no selection handle is captured.
    tester.binding.focusManager.primaryFocus?.unfocus();
    // Let the save land, then wait for the confetti (launched from
    // screen centre, behind the card) to arc out above the card.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 500));
    await _capture(tester, '07-celebration');
    // Let the overlay dismiss itself so no timers leak.
    await tester.pumpAndSettle();
  });

  testWidgets('08 dashboard dark', (tester) async {
    await _pumpApp(tester, themeMode: ThemeMode.dark);
    await _capture(tester, '08-dashboard-dark');
  });

  testWidgets('09 dashboard sunset theme', (tester) async {
    await _pumpApp(tester, themeId: 'sunset');
    await _capture(tester, '09-dashboard-sunset');
  });
}
