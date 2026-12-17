import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/providers.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_themes.dart';
import 'core/theme/motion.dart';
import 'l10n/app_localizations.dart';
import 'shared/widgets/templates/app_shell.dart';

/// Root widget: themes, localization, and the dashboard-first shell.
/// There is intentionally no login route — the app opens ready to use.
class WeightApp extends ConsumerWidget {
  const WeightApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final theme = AppThemes.byId(settings.themeId);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(theme),
      darkTheme: AppTheme.dark(theme),
      themeMode: settings.themeMode,
      locale: settings.localeCode == null
          ? null
          : Locale(settings.localeCode!),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // MotionScope wraps the navigator so routes, dialogs, sheets
      // and celebration overlays all honour the Animations setting.
      builder: (context, child) => MotionScope(
        animationsEnabled: settings.animationsEnabled,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const AppShell(),
    );
  }
}
