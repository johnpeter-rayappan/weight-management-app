import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Chart/history ranges offered in Insights.
enum DateRangeOption { week, month, quarter, all }

/// Molecule: range picker (7d / 30d / 90d / All).
///
/// Always spans the full width of its container with equal-width
/// segments, so its edges line up with the card below it instead of
/// hugging the left at content width. The selected check icon is
/// hidden — selection is shown by fill — so segment widths never
/// jitter when the selection changes. At enlarged text scales the
/// four labels no longer fit one row (e.g. Tamil "90 நாட்கள்"), so
/// it reflows to a 2×2 grid of equal full-width chips rather than
/// truncating or scrolling sideways.
class DateRangeSelector extends StatelessWidget {
  const DateRangeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final DateRangeOption selected;
  final ValueChanged<DateRangeOption> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = <DateRangeOption, String>{
      DateRangeOption.week: l10n.rangeWeek,
      DateRangeOption.month: l10n.rangeMonth,
      DateRangeOption.quarter: l10n.rangeQuarter,
      DateRangeOption.all: l10n.rangeAll,
    };
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    if (textScale > DesignTokens.largeTextScale) {
      return _RangeChipGrid(
        labels: labels,
        selected: selected,
        onChanged: onChanged,
      );
    }

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<DateRangeOption>(
        showSelectedIcon: false,
        segments: [
          for (final entry in labels.entries)
            ButtonSegment(
              value: entry.key,
              label: Text(
                entry.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onChanged(selection.first),
      ),
    );
  }
}

/// Large-text fallback: two equal columns of full-width chips,
/// equal heights per row, labels centred.
class _RangeChipGrid extends StatelessWidget {
  const _RangeChipGrid({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final Map<DateRangeOption, String> labels;
  final DateRangeOption selected;
  final ValueChanged<DateRangeOption> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = labels.keys.toList();
    Widget chip(DateRangeOption option) {
      return SizedBox(
        height: DesignTokens.minTapTarget,
        child: ChoiceChip(
          showCheckmark: false,
          label: SizedBox(
            width: double.infinity,
            child: Text(
              labels[option]!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          selected: selected == option,
          onSelected: (_) => onChanged(option),
        ),
      );
    }

    return Column(
      children: [
        for (var row = 0; row < options.length; row += 2) ...[
          if (row > 0) const SizedBox(height: DesignTokens.spaceSm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: chip(options[row])),
                const SizedBox(width: DesignTokens.spaceSm),
                Expanded(
                  child: row + 1 < options.length
                      ? chip(options[row + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

extension DateRangeOptionDays on DateRangeOption {
  /// Window length in days, or null for "all time".
  int? get days => switch (this) {
        DateRangeOption.week => 7,
        DateRangeOption.month => 30,
        DateRangeOption.quarter => 90,
        DateRangeOption.all => null,
      };
}
