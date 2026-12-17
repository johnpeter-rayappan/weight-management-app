import 'package:flutter/material.dart';

import '../../../domain/entities/app_settings.dart';
import '../../../l10n/app_localizations.dart';

/// Molecule: one configurable reminder row (time, label, on/off, delete).
/// Every control is labelled for assistive tech and meets the 48dp
/// target floor (icon-button theme + switch/list-tile defaults).
class ReminderTile extends StatelessWidget {
  const ReminderTile({
    super.key,
    required this.reminder,
    required this.onToggle,
    required this.onTapTime,
    required this.onDelete,
  });

  final ReminderTime reminder;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTapTime;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = TimeOfDay(hour: reminder.hour, minute: reminder.minute);
    return ListTile(
      leading: const Icon(Icons.alarm),
      title: Text(time.format(context)),
      subtitle: reminder.label.isEmpty ? null : Text(reminder.label),
      onTap: onTapTime,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: l10n.reminders,
            child: Switch(value: reminder.enabled, onChanged: onToggle),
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
