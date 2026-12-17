import 'package:flutter/material.dart';

import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/entities/weight_entry.dart';
import '../../../l10n/app_localizations.dart';

/// Molecule: one weigh-in row in the history list, with edit/delete actions.
class WeightEntryTile extends StatelessWidget {
  const WeightEntryTile({
    super.key,
    required this.entry,
    required this.unitSystem,
    required this.onEdit,
    required this.onDelete,
  });

  final WeightEntry entry;
  final UnitSystem unitSystem;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _slotLabel(AppLocalizations l10n) => switch (entry.slot) {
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
    final subtitle = [
      _slotLabel(l10n),
      DateHelpers.formatTime(entry.recordedAt, locale),
      if (entry.note.isNotEmpty) entry.note,
    ].join(' · ');

    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.monitor_weight_outlined)),
      title: Text(
        UnitConverter.formatWeight(entry.weightKg, unitSystem),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.edit,
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.delete,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
