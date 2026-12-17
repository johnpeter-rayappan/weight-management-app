import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weight_management_app/app.dart';
import 'package:weight_management_app/core/di/providers.dart';
import 'package:weight_management_app/core/theme/app_themes.dart';
import 'package:weight_management_app/domain/entities/app_settings.dart';
import 'package:weight_management_app/core/constants/app_constants.dart';
import 'package:weight_management_app/domain/services/reminder_scheduler.dart';
import 'package:weight_management_app/shared/widgets/atoms/animated_checkmark.dart';
import 'package:weight_management_app/shared/widgets/atoms/confetti_burst.dart';

/// No-op scheduler so settings saves in tests never touch the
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

void main() {
  // Phone-sized viewport so the bottom NavigationBar is used
  // (wide layouts switch to a NavigationRail).
  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'app opens straight to the dashboard with quick weight entry — '
    'no sign-in, no onboarding',
    (tester) async {
      usePhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
          ],
          child: const WeightApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Quick-entry field and Save button are immediately visible.
      expect(find.text("Today's weight"), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
      // Bottom navigation present; no login UI anywhere.
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.textContaining('Sign in'), findsNothing);
      expect(find.textContaining('Sign up'), findsNothing);
    },
  );

  testWidgets('saving a weight from the dashboard updates current weight',
      (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const WeightApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '72.4');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('72.4 kg'), findsWidgets);
  });

  testWidgets(
    'tablet width uses a navigation rail and two-column dashboard '
    'without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(834, 1112); // iPad portrait
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
          ],
          child: const WeightApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text("Today's weight"), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('dashboard survives 200% text scaling on a phone',
      (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(2),
          ),
          child: const WeightApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Today's weight"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'selecting a color theme applies instantly and persists',
    (tester) async {
      usePhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      Widget app() => ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(preferences),
              reminderSchedulerProvider
                  .overrideWithValue(_FakeReminderScheduler()),
            ],
            child: const WeightApp(),
          );

      Color lightPrimary() => tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .theme!
          .colorScheme
          .primary;

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      // Default theme is Forest (the original brand seed).
      final defaultPrimary = lightPrimary();
      expect(
        defaultPrimary,
        AppThemes.byId(AppThemes.defaultId).scheme(Brightness.light).primary,
      );

      // Open Settings and pick Violet from the theme grid.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Settings'),
        ),
      );
      await tester.pumpAndSettle();
      final violetCard = find.text('Violet');
      await tester.ensureVisible(violetCard);
      await tester.pumpAndSettle();
      await tester.tap(violetCard);
      await tester.pumpAndSettle();

      // Applied app-wide immediately, no restart.
      final violetPrimary =
          AppThemes.byId('violet').scheme(Brightness.light).primary;
      expect(lightPrimary(), violetPrimary);
      expect(lightPrimary(), isNot(defaultPrimary));

      // Persisted locally: a fresh app instance on the same storage
      // starts in Violet.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(lightPrimary(), violetPrimary);
    },
  );

  testWidgets('saving a weight shows the celebration overlay',
      (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const WeightApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '72.4');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    // Let the save land and the celebration start (first log also
    // unlocks the "First step" badge, so this is the big variant).
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(ConfettiBurst), findsOneWidget);
    expect(find.byType(AnimatedCheckmark), findsOneWidget);
    expect(find.textContaining('New badge unlocked'), findsOneWidget);

    // Celebration dismisses itself; logging was never blocked.
    await tester.pumpAndSettle();
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(find.text('72.4 kg'), findsWidgets);
  });

  testWidgets('animations off suppresses confetti but keeps the message',
      (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({
      AppConstants.keySettings: jsonEncode({'animationsEnabled': false}),
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const WeightApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '72.4');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // No confetti, but the encouraging message still appears.
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(find.textContaining('New badge unlocked'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('72.4 kg'), findsWidgets);
  });
}
