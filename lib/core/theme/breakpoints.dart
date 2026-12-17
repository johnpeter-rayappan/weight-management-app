import 'package:flutter/material.dart';

import 'design_tokens.dart';
import 'motion.dart';

/// Material Design 3 window size classes — the ONLY breakpoint
/// definition in the app. Pages and templates must ask here instead
/// of scattering magic widths.
///
/// - compact:  width < 600dp   (phones, portrait)
/// - medium:   600–840dp       (tablets portrait, foldables, large phones
///                              landscape)
/// - expanded: width > 840dp   (tablets landscape, desktop, web)
enum WindowSizeClass { compact, medium, expanded }

abstract final class Breakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  static WindowSizeClass ofWidth(double width) {
    if (width >= expanded) return WindowSizeClass.expanded;
    if (width >= medium) return WindowSizeClass.medium;
    return WindowSizeClass.compact;
  }

  static WindowSizeClass of(BuildContext context) =>
      ofWidth(MediaQuery.sizeOf(context).width);

  /// Horizontal page padding for the size class (M3 layout margins:
  /// 16dp compact, 24dp medium, 32dp expanded).
  static double pagePadding(WindowSizeClass sizeClass) => switch (sizeClass) {
        WindowSizeClass.compact => DesignTokens.pagePaddingCompact,
        WindowSizeClass.medium => DesignTokens.pagePaddingMedium,
        WindowSizeClass.expanded => DesignTokens.pagePaddingExpanded,
      };

  /// True when the user prefers reduced motion (WCAG 2.3.3 / platform
  /// accessibility setting). Animations must collapse to instant.
  static bool reducedMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Animation duration honouring reduced-motion AND the in-app
  /// Animations setting (see MotionScope in motion.dart).
  static Duration motion(BuildContext context, Duration duration) =>
      Motion.duration(context, duration);
}

extension WindowSizeClassX on WindowSizeClass {
  bool get isCompact => this == WindowSizeClass.compact;
  bool get isMedium => this == WindowSizeClass.medium;
  bool get isExpanded => this == WindowSizeClass.expanded;

  /// Medium and up get multi-column layouts and a navigation rail.
  bool get isWide => this != WindowSizeClass.compact;
}
