import 'package:flutter/material.dart';

import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';

/// Template: standard page container for every feature screen.
///
/// Applies the M3 layout rules in one place so pages never hard-code
/// margins or widths:
/// - page padding steps 16 → 24 → 32dp across window size classes,
/// - content is centred and capped at [maxWidth] (readable measure
///   for forms, wider for dashboards),
/// - safe-area insets are respected on notched/gesture devices,
/// - a single vertical scroll region with bottom breathing room.
class AdaptivePage extends StatelessWidget {
  const AdaptivePage({
    super.key,
    required this.children,
    this.maxWidth = DesignTokens.maxFormWidth,
    this.bottomPadding = DesignTokens.spaceXl,
  });

  final List<Widget> children;

  /// Role-based cap: [DesignTokens.maxFormWidth] (720) for forms,
  /// [DesignTokens.maxListWidth] (840) for lists,
  /// [DesignTokens.maxDashboardWidth] (1200) for dashboards/insights.
  final double maxWidth;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final sizeClass = Breakpoints.of(context);
    final padding = Breakpoints.pagePadding(sizeClass);
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              padding,
              DesignTokens.spaceMd,
              padding,
              bottomPadding,
            ),
            children: children,
          ),
        ),
      ),
    );
  }
}
