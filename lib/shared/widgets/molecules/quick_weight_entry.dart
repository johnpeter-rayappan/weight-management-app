import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../l10n/app_localizations.dart';
import '../atoms/press_scale.dart';

/// Molecule: the app's primary interaction — one field, one tap to save
/// today's weight. Shown at the top of the dashboard so logging takes
/// seconds, with no account, setup, or profile required.
class QuickWeightEntry extends StatefulWidget {
  const QuickWeightEntry({
    super.key,
    required this.unitSystem,
    required this.onSave,
    this.initialWeightKg,
  });

  final UnitSystem unitSystem;

  /// Called with the entered weight converted to kilograms.
  final Future<void> Function(double weightKg) onSave;

  /// Pre-fills the field with the latest weight for quick adjustment.
  final double? initialWeightKg;

  @override
  State<QuickWeightEntry> createState() => _QuickWeightEntryState();
}

class _QuickWeightEntryState extends State<QuickWeightEntry> {
  final _controller = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void didUpdateWidget(QuickWeightEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.unitSystem != widget.unitSystem) _prefill();
  }

  void _prefill() {
    final kg = widget.initialWeightKg;
    _controller.text = kg == null
        ? ''
        : UnitConverter.kgToWeightInput(kg, widget.unitSystem)
            .toStringAsFixed(1);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final parsed = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      setState(() => _error = l10n.invalidWeight);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final kg = UnitConverter.weightInputToKg(parsed, widget.unitSystem);
    await widget.onSave(kg);
    if (!mounted) return;
    setState(() => _saving = false);
    // Success feedback is the caller's celebration overlay
    // (checkmark + confetti + encouragement), not a snackbar —
    // one clear, joyful signal that never blocks the next entry.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    final field = TextField(
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      textInputAction: TextInputAction.done,
      style: theme.textTheme.headlineMedium,
      decoration: InputDecoration(
        // Visible label, not placeholder-only (WCAG 3.3.2).
        labelText: l10n.weight,
        hintText: '0.0',
        suffixText: UnitConverter.weightUnit(widget.unitSystem),
        errorText: _error,
        filled: true,
        fillColor: theme.colorScheme.surface,
      ),
      onSubmitted: (_) => _save(),
    );

    final saveButton = PressScale(
      child: FilledButton.icon(
      onPressed: _saving ? null : _save,
      icon: _saving
          ? SizedBox(
              width: DesignTokens.iconSm,
              height: DesignTokens.iconSm,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.check),
      label: Text(l10n.save),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, DesignTokens.fieldHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceLg,
        ),
      ),
      ),
    );

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.todaysWeight,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: DesignTokens.spaceSm),
            // Side-by-side on normal widths; stacked full-width when
            // the card is narrow or text is enlarged, so neither the
            // field nor the button is squeezed (WCAG 1.4.4/1.4.10).
            LayoutBuilder(
              builder: (context, constraints) {
                final stack = constraints.maxWidth < DesignTokens.stackBelowWidth ||
                    textScale > DesignTokens.largeTextScale;
                if (stack) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      field,
                      const SizedBox(height: DesignTokens.spaceSm),
                      saveButton,
                    ],
                  );
                }
                // Stretch so field and button share top AND bottom
                // edges (the field is taller than the button's
                // minimum height, and grows further with an error).
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: field),
                      const SizedBox(width: DesignTokens.spaceSm),
                      saveButton,
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
