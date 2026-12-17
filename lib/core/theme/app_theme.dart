import 'package:flutter/material.dart';

import 'app_themes.dart';
import 'design_tokens.dart';

/// Material Design 3 light/dark themes built from [DesignTokens] and
/// the user's selected [AppThemeDefinition] (see app_themes.dart).
///
/// - Color: full M3 role set generated from the theme's seed, so
///   every foreground/background role pair meets WCAG 2.2 AA
///   contrast in both brightnesses by construction. Theme choice
///   and light/dark/system mode are independent settings.
/// - Type: explicit M3 type scale (display → label) so hierarchy is
///   a token decision, not per-widget fontWeight overrides.
/// - Shape: M3 corner scale via [DesignTokens] radii.
/// - Targets: every interactive component theme enforces the 48dp
///   minimum (Material + Apple HIG 44pt + WCAG 2.2).
abstract final class AppTheme {
  static ThemeData light(AppThemeDefinition theme) =>
      _build(theme, Brightness.light);

  static ThemeData dark(AppThemeDefinition theme) =>
      _build(theme, Brightness.dark);

  /// M3 type scale. Weights follow the spec (400 regular / 500 medium);
  /// emphasis comes from size and role, not ad-hoc bolding.
  static const TextTheme _typeScale = TextTheme(
    displayLarge: TextStyle(fontSize: 57, height: 1.12, letterSpacing: -0.25),
    displayMedium: TextStyle(fontSize: 45, height: 1.16),
    displaySmall: TextStyle(fontSize: 36, height: 1.22),
    headlineLarge: TextStyle(fontSize: 32, height: 1.25),
    headlineMedium: TextStyle(fontSize: 28, height: 1.29),
    headlineSmall: TextStyle(fontSize: 24, height: 1.33),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 1.27,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 1.5,
      letterSpacing: 0.15,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      height: 1.43,
      letterSpacing: 0.1,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5, letterSpacing: 0.5),
    bodyMedium: TextStyle(fontSize: 14, height: 1.43, letterSpacing: 0.25),
    bodySmall: TextStyle(fontSize: 12, height: 1.33, letterSpacing: 0.4),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.43,
      letterSpacing: 0.1,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 1.33,
      letterSpacing: 0.5,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 1.45,
      letterSpacing: 0.5,
      fontWeight: FontWeight.w500,
    ),
  );

  static ThemeData _build(AppThemeDefinition theme, Brightness brightness) {
    final scheme = theme.scheme(brightness);
    const minTarget = Size(0, DesignTokens.minTapTarget);
    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
    );

    // Material 3 is the default since Flutter 3.16; the old
    // useMaterial3 flag is deprecated, so it is not set.
    return ThemeData(
      colorScheme: scheme,
      textTheme: _typeScale,
      // Standard density everywhere: adaptivePlatformDensity shrinks
      // targets on desktop below the 48dp floor.
      visualDensity: VisualDensity.standard,
      // Visible keyboard focus (WCAG 2.4.7) on web/desktop.
      focusColor: scheme.primary.withValues(alpha: 0.24),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: DesignTokens.elevationNone,
        scrolledUnderElevation: DesignTokens.elevationCard,
        surfaceTintColor: scheme.surfaceTint,
        titleTextStyle: _typeScale.titleLarge?.copyWith(
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: DesignTokens.elevationCard,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: minTarget, shape: pill),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: minTarget, shape: pill),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minTarget, shape: pill),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(DesignTokens.minTapTarget),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: minTarget,
          shape: pill,
          textStyle: _typeScale.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        labelStyle: _typeScale.labelLarge,
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceSm,
          vertical: DesignTokens.spaceSm,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceMd,
          vertical: DesignTokens.spaceMd,
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceMd,
        ),
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: _typeScale.bodyLarge?.copyWith(
          color: scheme.onSurface,
        ),
        subtitleTextStyle: _typeScale.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: scheme.secondaryContainer,
        backgroundColor: scheme.surfaceContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => _typeScale.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onSecondaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: _typeScale.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: _typeScale.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignTokens.radiusXl),
          ),
        ),
        // Sheets must not stretch edge-to-edge on tablet/desktop.
        constraints: const BoxConstraints(
          maxWidth: DesignTokens.maxSheetWidth,
        ),
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
        ),
        textStyle: _typeScale.bodySmall?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
    );
  }
}
