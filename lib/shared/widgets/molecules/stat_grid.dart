import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';

/// Molecule: adaptive grid of stat cards.
///
/// Column count follows the available width AND the user's text
/// scale (WCAG 1.4.4 resize-text): cards reflow to fewer, wider
/// columns instead of clipping when text is enlarged. Cards in a
/// row stretch to equal height and equal width — including a
/// short final row, which keeps the column widths via spacers —
/// so card edges form a clean grid at every size.
class StatGrid extends StatelessWidget {
  const StatGrid({
    super.key,
    required this.children,
    this.minCardWidth = 150,
    this.maxColumns = 4,
  });

  final List<Widget> children;

  /// Narrowest a card may get before the grid drops a column.
  final double minCardWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Enlarged text needs wider cards: scale the minimum with it.
        final effectiveMin = minCardWidth * (textScale > 1 ? textScale : 1);
        var columns = (width / effectiveMin).floor();
        if (columns < 1) columns = 1;
        if (columns > maxColumns) columns = maxColumns;
        if (columns > children.length) columns = children.length;

        return Column(
          children: [
            for (var row = 0; row < children.length; row += columns) ...[
              if (row > 0) const SizedBox(height: DesignTokens.spaceSm),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < columns; col++) ...[
                      if (col > 0)
                        const SizedBox(width: DesignTokens.spaceSm),
                      Expanded(
                        child: row + col < children.length
                            ? children[row + col]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
