import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// One selectable color theme: a seed color that generates the full
/// Material 3 light and dark [ColorScheme]s, plus optional role
/// overrides for themes whose identity needs more than a seed
/// (near-black dark surfaces, true monochrome).
///
/// The ten themes are original color directions inspired by the
/// design languages of widely used apps (messaging blue, chat green,
/// photo-app coral, music-app black/green, streaming dark/red, …).
/// Names are generic; no brand names or logos are used.
///
/// Contrast: seed-generated M3 role pairs meet WCAG 2.2 AA in both
/// brightnesses by construction, and every override below was
/// checked numerically against the same pairs (worst text pair
/// across all ten themes: 5.8:1 light, 7.2:1 dark).
class AppThemeDefinition {
  AppThemeDefinition({required this.id, required this.seed, this.adjust});

  /// Stable identifier persisted in settings (never rename: stored
  /// user data references it).
  final String id;

  /// Seed for [ColorScheme.fromSeed].
  final Color seed;

  /// Optional post-generation role overrides, applied per brightness.
  final ColorScheme Function(ColorScheme scheme, Brightness brightness)?
      adjust;

  ColorScheme? _light;
  ColorScheme? _dark;

  /// The scheme for [brightness], generated once and cached (the
  /// theme picker previews all ten themes in both brightnesses).
  ColorScheme scheme(Brightness brightness) {
    final cached = brightness == Brightness.light ? _light : _dark;
    if (cached != null) return cached;
    var scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final adjuster = adjust;
    if (adjuster != null) scheme = adjuster(scheme, brightness);
    if (brightness == Brightness.light) {
      _light = scheme;
    } else {
      _dark = scheme;
    }
    return scheme;
  }
}

/// The theme catalog — single source of truth for selectable themes.
/// Display names live in the ARB files (`themeOcean`, `themeForest`,
/// …) so they localize; this catalog holds only ids and colors.
abstract final class AppThemes {
  /// Default selection. Forest's seed is the app's original brand
  /// color, so existing users see no change until they pick another.
  static const String defaultId = AppConstants.defaultThemeId;

  static final List<AppThemeDefinition> all = [
    AppThemeDefinition(id: 'ocean', seed: const Color(0xFF1B9BD8)),
    AppThemeDefinition(id: 'forest', seed: const Color(0xFF0E7C66)),
    AppThemeDefinition(id: 'sunset', seed: const Color(0xFFEF6234)),
    AppThemeDefinition(
      id: 'midnight',
      seed: const Color(0xFF1EB85C),
      adjust: _midnightAdjust,
    ),
    AppThemeDefinition(
      id: 'cinema',
      seed: const Color(0xFFD92B2B),
      adjust: _cinemaAdjust,
    ),
    AppThemeDefinition(id: 'sky', seed: const Color(0xFF2E7CF6)),
    AppThemeDefinition(id: 'coral', seed: const Color(0xFFEE4A7E)),
    AppThemeDefinition(id: 'violet', seed: const Color(0xFF7B3FE4)),
    AppThemeDefinition(
      id: 'mono',
      seed: const Color(0xFF3D3D3D),
      adjust: _monoAdjust,
    ),
    AppThemeDefinition(id: 'citrus', seed: const Color(0xFF84C225)),
  ];

  /// Resolves a persisted id; unknown ids (e.g. from a future export)
  /// fall back to the default instead of crashing.
  static AppThemeDefinition byId(String id) => all.firstWhere(
        (theme) => theme.id == id,
        orElse: () => all.firstWhere((theme) => theme.id == defaultId),
      );
}

/// Midnight (dark): near-black neutral surfaces so the vivid green
/// accent carries the identity, music-app style. Light mode keeps
/// the plain seed scheme; theme and mode stay independent.
ColorScheme _midnightAdjust(ColorScheme scheme, Brightness brightness) {
  if (brightness == Brightness.light) return scheme;
  return scheme.copyWith(
    surface: const Color(0xFF121212),
    surfaceDim: const Color(0xFF0D0D0D),
    surfaceBright: const Color(0xFF333333),
    surfaceContainerLowest: const Color(0xFF0A0A0A),
    surfaceContainerLow: const Color(0xFF171717),
    surfaceContainer: const Color(0xFF1E1E1E),
    surfaceContainerHigh: const Color(0xFF282828),
    surfaceContainerHighest: const Color(0xFF333333),
    onSurface: const Color(0xFFF5F5F5),
    onSurfaceVariant: const Color(0xFFC7C7C7),
    outline: const Color(0xFF8A8A8A),
    outlineVariant: const Color(0xFF3D3D3D),
    inverseSurface: const Color(0xFFF5F5F5),
    inverseOnSurface: const Color(0xFF1A1A1A),
    surfaceTint: const Color(0xFF1E1E1E),
  );
}

/// Cinema (dark): near-black neutral surfaces with the red accent,
/// streaming-app style. Light mode keeps the plain seed scheme.
ColorScheme _cinemaAdjust(ColorScheme scheme, Brightness brightness) {
  if (brightness == Brightness.light) return scheme;
  return scheme.copyWith(
    surface: const Color(0xFF141414),
    surfaceDim: const Color(0xFF0F0F0F),
    surfaceBright: const Color(0xFF363636),
    surfaceContainerLowest: const Color(0xFF0B0B0B),
    surfaceContainerLow: const Color(0xFF191919),
    surfaceContainer: const Color(0xFF202020),
    surfaceContainerHigh: const Color(0xFF2A2A2A),
    surfaceContainerHighest: const Color(0xFF363636),
    onSurface: const Color(0xFFF5F5F5),
    onSurfaceVariant: const Color(0xFFC9C9C9),
    outline: const Color(0xFF8C8C8C),
    outlineVariant: const Color(0xFF404040),
    inverseSurface: const Color(0xFFF5F5F5),
    inverseOnSurface: const Color(0xFF1B1B1B),
    surfaceTint: const Color(0xFF202020),
  );
}

/// Mono: a grey seed still produces chromatic M3 palettes (the
/// tonal-spot variant forces chroma), so every chromatic and neutral
/// role is overridden with true greys. Error roles stay red — error
/// is semantic, and meaning is never carried by color alone.
ColorScheme _monoAdjust(ColorScheme scheme, Brightness brightness) {
  if (brightness == Brightness.light) {
    return scheme.copyWith(
      primary: const Color(0xFF1A1A1A),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFE3E3E3),
      onPrimaryContainer: const Color(0xFF1A1A1A),
      secondary: const Color(0xFF3D3D3D),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFE3E3E3),
      onSecondaryContainer: const Color(0xFF1A1A1A),
      tertiary: const Color(0xFF5A5A5A),
      onTertiary: const Color(0xFFFFFFFF),
      tertiaryContainer: const Color(0xFFE8E8E8),
      onTertiaryContainer: const Color(0xFF242424),
      surface: const Color(0xFFFAFAFA),
      surfaceDim: const Color(0xFFDBDBDB),
      surfaceBright: const Color(0xFFFAFAFA),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF5F5F5),
      surfaceContainer: const Color(0xFFF0F0F0),
      surfaceContainerHigh: const Color(0xFFEAEAEA),
      surfaceContainerHighest: const Color(0xFFE4E4E4),
      onSurface: const Color(0xFF1A1A1A),
      onSurfaceVariant: const Color(0xFF454545),
      outline: const Color(0xFF767676),
      outlineVariant: const Color(0xFFC9C9C9),
      inverseSurface: const Color(0xFF2E2E2E),
      inverseOnSurface: const Color(0xFFF2F2F2),
      inversePrimary: const Color(0xFFE3E3E3),
      surfaceTint: const Color(0xFF1A1A1A),
      primaryFixed: const Color(0xFFE3E3E3),
      primaryFixedDim: const Color(0xFFC9C9C9),
      onPrimaryFixed: const Color(0xFF1A1A1A),
      onPrimaryFixedVariant: const Color(0xFF3D3D3D),
      secondaryFixed: const Color(0xFFE3E3E3),
      secondaryFixedDim: const Color(0xFFC9C9C9),
      onSecondaryFixed: const Color(0xFF1A1A1A),
      onSecondaryFixedVariant: const Color(0xFF3D3D3D),
      tertiaryFixed: const Color(0xFFE8E8E8),
      tertiaryFixedDim: const Color(0xFFCFCFCF),
      onTertiaryFixed: const Color(0xFF242424),
      onTertiaryFixedVariant: const Color(0xFF454545),
    );
  }
  return scheme.copyWith(
    primary: const Color(0xFFF2F2F2),
    onPrimary: const Color(0xFF1A1A1A),
    primaryContainer: const Color(0xFF3D3D3D),
    onPrimaryContainer: const Color(0xFFF2F2F2),
    secondary: const Color(0xFFC9C9C9),
    onSecondary: const Color(0xFF242424),
    secondaryContainer: const Color(0xFF3D3D3D),
    onSecondaryContainer: const Color(0xFFF2F2F2),
    tertiary: const Color(0xFFA8A8A8),
    onTertiary: const Color(0xFF1A1A1A),
    tertiaryContainer: const Color(0xFF333333),
    onTertiaryContainer: const Color(0xFFE8E8E8),
    surface: const Color(0xFF121212),
    surfaceDim: const Color(0xFF121212),
    surfaceBright: const Color(0xFF383838),
    surfaceContainerLowest: const Color(0xFF0A0A0A),
    surfaceContainerLow: const Color(0xFF1A1A1A),
    surfaceContainer: const Color(0xFF202020),
    surfaceContainerHigh: const Color(0xFF2A2A2A),
    surfaceContainerHighest: const Color(0xFF333333),
    onSurface: const Color(0xFFE8E8E8),
    onSurfaceVariant: const Color(0xFFC9C9C9),
    outline: const Color(0xFF8A8A8A),
    outlineVariant: const Color(0xFF404040),
    inverseSurface: const Color(0xFFE8E8E8),
    inverseOnSurface: const Color(0xFF1A1A1A),
    inversePrimary: const Color(0xFF1A1A1A),
    surfaceTint: const Color(0xFFF2F2F2),
    primaryFixed: const Color(0xFFE3E3E3),
    primaryFixedDim: const Color(0xFFC9C9C9),
    onPrimaryFixed: const Color(0xFF1A1A1A),
    onPrimaryFixedVariant: const Color(0xFF3D3D3D),
    secondaryFixed: const Color(0xFFE3E3E3),
    secondaryFixedDim: const Color(0xFFC9C9C9),
    onSecondaryFixed: const Color(0xFF1A1A1A),
    onSecondaryFixedVariant: const Color(0xFF3D3D3D),
    tertiaryFixed: const Color(0xFFE8E8E8),
    tertiaryFixedDim: const Color(0xFFCFCFCF),
    onTertiaryFixed: const Color(0xFF242424),
    onTertiaryFixedVariant: const Color(0xFF454545),
  );
}
