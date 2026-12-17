import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';

/// Atom: section heading with optional trailing action.
/// Announced as a heading to assistive tech (WCAG 1.3.1 / 2.4.6).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.topPadding = DesignTokens.spaceLg,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Space above the heading. Defaults to the section separation;
  /// pass [DesignTokens.spaceMd] when the header is the first thing
  /// on a page so it lines up with other pages' first content.
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: topPadding,
        bottom: DesignTokens.spaceSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
