import 'package:flutter/material.dart';

/// Design tokens — the single source of truth for visual values.
///
/// Follows Material Design 3 token scales (color roles come from the
/// seeded [ColorScheme] in `app_theme.dart`; spacing follows the 8pt
/// grid with a 4pt sub-grid; shape follows the M3 corner scale).
/// Atomic-design components must reference these tokens instead of
/// hard-coding colors, spacing, radii, or sizes, so the whole app can
/// be re-themed in one place.
abstract final class DesignTokens {
  // Brand palette. Theme seed colors live in the theme catalog
  // (app_themes.dart) — users pick one of ten themes, each generating
  // its own M3 scheme. Accent/success/danger are reserved semantic
  // hues and must never be the sole carrier of meaning (WCAG 1.4.1)
  // — pair with an icon or text label.
  static const Color accent = Color(0xFFF2A93B); // warm amber (motivation)
  static const Color danger = Color(0xFFC0392B);
  static const Color success = Color(0xFF1E9E6A);

  // Spacing scale — 8pt grid (4pt sub-grid for tight internal gaps).
  static const double spaceXxs = 2;
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;
  static const double spaceXxl = 48;

  // Page padding per M3 window size class (see breakpoints.dart).
  static const double pagePaddingCompact = 16;
  static const double pagePaddingMedium = 24;
  static const double pagePaddingExpanded = 32;

  // M3 shape scale: extra-small 4, small 8, medium 12, large 16,
  // extra-large 28, full.
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  // M3 elevation levels (dp). Cards sit at level 1 with tonal surface
  // containers doing most of the separation work.
  static const double elevationNone = 0;
  static const double elevationCard = 1;
  static const double elevationRaised = 3;

  // Icon sizes (M3: 18–20dp in dense rows, 24dp standard, 40+ illustrative).
  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double iconLg = 40;
  static const double iconXl = 56;

  // Minimum touch target: 48dp satisfies Material guidance, Apple HIG
  // (44pt) and WCAG 2.2 target-size criteria.
  static const double minTapTarget = 48;

  // Standard form-field height (M3 text field). Date/time selector
  // fields and primary form buttons match it so rows of controls
  // share one baseline and height instead of ragged edges.
  static const double fieldHeight = 56;

  // Content max widths per layout role. Forms/lists stay at a readable
  // measure; dashboards use the extra room on tablet/desktop.
  static const double maxFormWidth = 720;
  static const double maxListWidth = 840;
  static const double maxDashboardWidth = 1200;
  static const double maxSheetWidth = 640;

  // Back-compat alias: readable measure for single-column content.
  static const double maxContentWidth = maxFormWidth;

  // Motion (M3 duration scale + emphasized easing). Always gate on
  // Motion.enabled(context) — platform reduced-motion OR the in-app
  // Animations setting collapses everything to instant/fade-only.
  static const Duration motionFast = Duration(milliseconds: 150);
  static const Duration motionMedium = Duration(milliseconds: 300);
  static const Duration motionSlow = Duration(milliseconds: 500);

  /// Number count-up/down and progress sweeps.
  static const Duration motionCountUp = Duration(milliseconds: 650);

  /// Chart line draw-in / range-change morph.
  static const Duration motionChart = Duration(milliseconds: 650);

  /// Weight-saved celebration (checkmark + confetti + message).
  static const Duration motionCelebration = Duration(milliseconds: 1600);

  /// Bigger celebration for badge unlocks / goal reached.
  static const Duration motionCelebrationBig =
      Duration(milliseconds: 2400);

  /// Per-item delay step for staggered list entrances (first ~8 items).
  static const Duration motionStaggerStep = Duration(milliseconds: 40);

  /// Gentle empty-state float loop.
  static const Duration motionFloat = Duration(milliseconds: 2400);

  /// M3 emphasized easing — the default for expressive motion.
  static const Curve motionEmphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve motionCurve = Curves.easeOutCubic;

  // Component-level reflow point: below this card width (or above
  // 1.4x text scale) side-by-side rows stack vertically.
  static const double stackBelowWidth = 340;
  static const double largeTextScale = 1.4;

  // Chart geometry.
  static const double chartHeightCompact = 220;
  static const double chartHeightWide = 300;
  static const double chartAxisReservedWidth = 48;
  static const double chartAxisReservedHeight = 32;

  // Theme-picker swatch preview (split light/dark mini-preview).
  static const double themePreviewHeight = 56;
  static const double themeSwatchDotPrimary = 20;
  static const double themeSwatchDot = 14;
}
