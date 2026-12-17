import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/entities/weight_entry.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/atoms/app_button.dart';
import '../../../shared/widgets/atoms/app_text_field.dart';
import '../../../shared/widgets/molecules/app_date_field.dart';

/// Result returned by [WeightEntryForm] when the user saves.
typedef WeightEntryFormResult = ({
  double weightKg,
  DateTime recordedAt,
  TimeSlot slot,
  String note,
});

/// Full weigh-in form: weight, date, time, timing slot, note.
/// Used for both adding (with FAB) and editing an existing entry.
/// The dashboard quick-entry covers the common case; this form is for
/// back-dating, multiple timings per day, and corrections.
class WeightEntryForm extends StatefulWidget {
  const WeightEntryForm({
    super.key,
    required this.unitSystem,
    this.existing,
  });

  final UnitSystem unitSystem;
  final WeightEntry? existing;

  /// Shows the form as a modal bottom sheet; resolves to null on cancel.
  static Future<WeightEntryFormResult?> show(
    BuildContext context, {
    required UnitSystem unitSystem,
    WeightEntry? existing,
  }) {
    return showModalBottomSheet<WeightEntryFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: WeightEntryForm(unitSystem: unitSystem, existing: existing),
      ),
    );
  }

  @override
  State<WeightEntryForm> createState() => _WeightEntryFormState();
}

class _WeightEntryFormState extends State<WeightEntryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightController;
  late final TextEditingController _noteController;
  late DateTime _date;
  late TimeOfDay _time;
  late TimeSlot _slot;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final initialTime = existing?.recordedAt ?? DateTime.now();
    _date = DateHelpers.startOfDay(initialTime);
    _time = TimeOfDay.fromDateTime(initialTime);
    _slot = existing?.slot ?? TimeSlot.fromTime(initialTime);
    _weightController = TextEditingController(
      text: existing == null
          ? ''
          : UnitConverter.kgToWeightInput(
              existing.weightKg,
              widget.unitSystem,
            ).toStringAsFixed(1),
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _validateWeight(String? value) {
    final l10n = AppLocalizations.of(context);
    final parsed = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (parsed == null) return l10n.invalidWeight;
    final kg = UnitConverter.weightInputToKg(parsed, widget.unitSystem);
    if (kg < AppConstants.minWeightKg || kg > AppConstants.maxWeightKg) {
      return l10n.invalidWeight;
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final parsed =
        double.parse(_weightController.text.trim().replaceAll(',', '.'));
    Navigator.pop<WeightEntryFormResult>(context, (
      weightKg: UnitConverter.weightInputToKg(parsed, widget.unitSystem),
      recordedAt: DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      ),
      slot: _slot,
      note: _noteController.text.trim(),
    ));
  }

  String _slotLabel(AppLocalizations l10n, TimeSlot slot) => switch (slot) {
        TimeSlot.morning => l10n.slotMorning,
        TimeSlot.afternoon => l10n.slotAfternoon,
        TimeSlot.evening => l10n.slotEvening,
        TimeSlot.night => l10n.slotNight,
        TimeSlot.custom => l10n.slotCustom,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.spaceMd),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.existing == null ? l10n.addEntry : l10n.edit,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              AppTextField(
                controller: _weightController,
                label: l10n.weight,
                suffixText: UnitConverter.weightUnit(widget.unitSystem),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: _validateWeight,
                autofocus: widget.existing == null,
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              // Date + time as two equal-width fields sharing one
              // baseline with the text fields; stacked full-width
              // when narrow or text is enlarged.
              LayoutBuilder(
                builder: (context, constraints) {
                  final stack = constraints.maxWidth <
                          DesignTokens.stackBelowWidth ||
                      MediaQuery.textScalerOf(context).scale(1) >
                          DesignTokens.largeTextScale;
                  final dateField = AppDateField(
                    label: l10n.date,
                    value: DateHelpers.formatShortDay(_date, locale),
                    icon: Icons.calendar_today_outlined,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  );
                  final timeField = AppDateField(
                    label: l10n.time,
                    value: _time.format(context),
                    icon: Icons.schedule_outlined,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _time,
                      );
                      if (picked != null) {
                        setState(() {
                          _time = picked;
                          _slot = TimeSlot.fromTime(
                            DateTime(2000, 1, 1, picked.hour, picked.minute),
                          );
                        });
                      }
                    },
                  );
                  if (stack) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        dateField,
                        const SizedBox(height: DesignTokens.spaceSm),
                        timeField,
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: dateField),
                        const SizedBox(width: DesignTokens.spaceSm),
                        Expanded(child: timeField),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              // Timing slots as an equal-width chip grid (3 across,
              // 2 at enlarged text) instead of a ragged wrap.
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      MediaQuery.textScalerOf(context).scale(1) >
                              DesignTokens.largeTextScale
                          ? 2
                          : 3;
                  final slots = TimeSlot.values;
                  Widget chip(TimeSlot slot) {
                    return SizedBox(
                      height: DesignTokens.minTapTarget,
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: SizedBox(
                          width: double.infinity,
                          child: Text(
                            _slotLabel(l10n, slot),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        selected: _slot == slot,
                        onSelected: (_) => setState(() => _slot = slot),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (var row = 0; row < slots.length; row += columns) ...[
                        if (row > 0)
                          const SizedBox(height: DesignTokens.spaceSm),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var col = 0; col < columns; col++) ...[
                                if (col > 0)
                                  const SizedBox(
                                    width: DesignTokens.spaceSm,
                                  ),
                                Expanded(
                                  child: row + col < slots.length
                                      ? chip(slots[row + col])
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
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              AppTextField(
                controller: _noteController,
                label: l10n.note,
              ),
              const SizedBox(height: DesignTokens.spaceLg),
              AppButton(
                label: l10n.save,
                icon: Icons.check,
                expand: true,
                onPressed: _submit,
              ),
              const SizedBox(height: DesignTokens.spaceSm),
              AppButton(
                label: l10n.cancel,
                filled: false,
                expand: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
