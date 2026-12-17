import 'package:flutter/material.dart';

import '../../../core/theme/app_themes.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Localized display name for a theme id from the catalog
/// (core/theme/app_themes.dart holds ids and colors only).
String themeDisplayName(AppLocalizations l10n, String id) => switch (id) {
      'ocean' => l10n.themeOcean,
      'forest' => l10n.themeForest,
      'sunset' => l10n.themeSunset,
      'midnight' => l10n.themeMidnight,
      'cinema' => l10n.themeCinema,
      'sky' => l10n.themeSky,
      'coral' => l10n.themeCoral,
      'violet' => l10n.themeViolet,
      'mono' => l10n.themeMono,
      'citrus' => l10n.themeCitrus,
      _ => id,
    };

/// Molecule: grid of selectable color-theme swatch cards.
///
/// Mobile-first: two columns on phones, more as width allows
/// (tablet/desktop). Each card previews the theme in both
/// brightnesses (split light/dark surface with primary/secondary/
/// tertiary dots) so the choice is informed whatever the current
/// light/dark/system mode is. Selection is shown by border + check
/// badge + semantics, never by color alone (WCAG 1.4.1), and cards
/// size to content so names never clip at 200% text scaling.
class ThemePicker extends StatelessWidget {
  const ThemePicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // ~160dp per card: 2 columns on phones, up to 5 on wide
        // layouts (settings content is capped at form width).
        final columns =
            (constraints.maxWidth / 160).floor().clamp(2, 5).toInt();
        final themes = AppThemes.all;
        final rows = <Widget>[];
        for (var start = 0; start < themes.length; start += columns) {
          final rowThemes = themes.skip(start).take(columns).toList();
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < columns; i++) ...[
                    if (i > 0) const SizedBox(width: DesignTokens.spaceSm),
                    Expanded(
                      child: i < rowThemes.length
                          ? ThemeSwatchCard(
                              theme: rowThemes[i],
                              selected: rowThemes[i].id == selectedId,
                              onTap: () => onSelected(rowThemes[i].id),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
          if (start + columns < themes.length) {
            rows.add(const SizedBox(height: DesignTokens.spaceSm));
          }
        }
        return Column(children: rows);
      },
    );
  }
}

/// One theme swatch card: split light/dark preview, name, and a
/// check badge when selected. Whole card is the tap target
/// (well above the 48dp minimum).
class ThemeSwatchCard extends StatelessWidget {
  const ThemeSwatchCard({
    super.key,
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final AppThemeDefinition theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final name = themeDisplayName(l10n, theme.id);
    final radius = BorderRadius.circular(DesignTokens.radiusLg);
    return Semantics(
      button: true,
      selected: selected,
      label: selected ? '$name, ${l10n.selected}' : name,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.spaceSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ThemePreview(theme: theme),
                  const SizedBox(height: DesignTokens.spaceSm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: Theme.of(context).textTheme.labelLarge,
                          maxLines: 2,
                        ),
                      ),
                      const SizedBox(width: DesignTokens.spaceXs),
                      // Fixed slot so names align whether or not the
                      // check badge is showing.
                      SizedBox(
                        width: DesignTokens.iconMd,
                        height: DesignTokens.iconMd,
                        child: selected
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  size: DesignTokens.iconSm,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Split light/dark mini-preview: each half shows the theme's
/// surface with its primary, secondary, and tertiary colors.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.theme});

  final AppThemeDefinition theme;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
      child: SizedBox(
        height: DesignTokens.themePreviewHeight,
        child: Row(
          children: [
            Expanded(
              child: _PreviewHalf(scheme: theme.scheme(Brightness.light)),
            ),
            Expanded(
              child: _PreviewHalf(scheme: theme.scheme(Brightness.dark)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewHalf extends StatelessWidget {
  const _PreviewHalf({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: scheme.surface,
      child: Center(
        // Scale down rather than overflow on the narrowest phones.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dot(scheme.primary, DesignTokens.themeSwatchDotPrimary),
              const SizedBox(width: DesignTokens.spaceXs),
              _dot(scheme.secondary, DesignTokens.themeSwatchDot),
              const SizedBox(width: DesignTokens.spaceXs),
              _dot(scheme.tertiary, DesignTokens.themeSwatchDot),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
