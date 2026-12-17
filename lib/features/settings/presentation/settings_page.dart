import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/di/providers.dart';
import '../../../core/errors/failures.dart';
import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/file_writer.dart';
import '../../../core/utils/id_generator.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/atoms/section_header.dart';
import '../../../shared/widgets/molecules/confirm_dialog.dart';
import '../../../shared/widgets/molecules/reminder_tile.dart';
import '../../../shared/widgets/molecules/theme_picker.dart';
import '../../../shared/widgets/templates/adaptive_page.dart';

/// Settings: appearance, language, multiple daily reminders, habit goals,
/// and full control of the local data (export / import / delete).
/// No account exists anywhere in this app — nothing here signs you in.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  /// Segment icons need room: wide layout and normal text scale.
  bool _showSegmentIcons(BuildContext context) =>
      Breakpoints.of(context).isWide &&
      MediaQuery.textScalerOf(context).scale(1) <=
          DesignTokens.largeTextScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final scheduler = ref.watch(reminderSchedulerProvider);

    return AdaptivePage(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(l10n.profile),
            subtitle: Text(l10n.optionalProfileHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenProfile,
          ),
        ),
        SectionHeader(title: l10n.theme),
        // Ten color themes, applied instantly app-wide and saved
        // locally. Independent of the light/dark/system mode below:
        // every theme works in every mode.
        ThemePicker(
          selectedId: settings.themeId,
          onSelected: (id) => ref
              .read(settingsProvider.notifier)
              .update(settings.copyWith(themeId: id)),
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        Padding(
          padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.themeMode,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ),
        // Equal full-width segments. Icons only where they fit
        // (wide layouts, normal text scale) so phone segments never
        // squeeze or overflow; no check icon, so widths don't
        // jitter when the selection changes.
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: ThemeMode.system,
              label: Text(
                l10n.themeSystem,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              icon: _showSegmentIcons(context)
                  ? const Icon(Icons.brightness_auto_outlined)
                  : null,
            ),
            ButtonSegment(
              value: ThemeMode.light,
              label: Text(
                l10n.themeLight,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              icon: _showSegmentIcons(context)
                  ? const Icon(Icons.light_mode_outlined)
                  : null,
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text(
                l10n.themeDark,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              icon: _showSegmentIcons(context)
                  ? const Icon(Icons.dark_mode_outlined)
                  : null,
            ),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (selection) => ref
              .read(settingsProvider.notifier)
              .update(settings.copyWith(themeMode: selection.first)),
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        // Motivational motion on/off. Platform reduced-motion
        // always wins over this setting (see MotionScope).
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.animation_outlined),
            title: Text(l10n.animations),
            subtitle: Text(l10n.animationsHint),
            value: settings.animationsEnabled,
            onChanged: (enabled) => ref
                .read(settingsProvider.notifier)
                .update(settings.copyWith(animationsEnabled: enabled)),
          ),
        ),
        SectionHeader(title: l10n.language),
        DropdownButtonFormField<String?>(
          // ignore: deprecated_member_use
          value: settings.localeCode,
          decoration: InputDecoration(labelText: l10n.language),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(l10n.systemDefault),
            ),
            const DropdownMenuItem<String?>(
              value: 'en',
              child: Text('English'),
            ),
            const DropdownMenuItem<String?>(
              value: 'ta',
              child: Text('தமிழ் (Tamil)'),
            ),
          ],
          onChanged: (value) => ref.read(settingsProvider.notifier).update(
                value == null
                    ? settings.copyWith(clearLocale: true)
                    : settings.copyWith(localeCode: value),
              ),
        ),
        SectionHeader(title: l10n.reminders),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined),
                title: Text(l10n.enableNotifications),
                value: settings.notificationsEnabled,
                onChanged: (enabled) async {
                  if (enabled) {
                    await scheduler.requestPermission();
                  }
                  await ref.read(settingsProvider.notifier).update(
                        settings.copyWith(notificationsEnabled: enabled),
                      );
                },
              ),
              if (!scheduler.isSupported)
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(
                    l10n.remindersWebNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              for (final reminder in settings.reminders)
                ReminderTile(
                  reminder: reminder,
                  onToggle: (enabled) => _updateReminder(
                    ref,
                    settings,
                    reminder.copyWith(enabled: enabled),
                  ),
                  onTapTime: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: reminder.hour,
                        minute: reminder.minute,
                      ),
                    );
                    if (picked != null) {
                      await _updateReminder(
                        ref,
                        settings,
                        reminder.copyWith(
                          hour: picked.hour,
                          minute: picked.minute,
                        ),
                      );
                    }
                  },
                  onDelete: () => ref.read(settingsProvider.notifier).update(
                        settings.copyWith(
                          reminders: settings.reminders
                              .where((r) => r.id != reminder.id)
                              .toList(),
                        ),
                      ),
                ),
              ListTile(
                leading: const Icon(Icons.add_alarm),
                title: Text(l10n.addReminder),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: const TimeOfDay(hour: 7, minute: 0),
                  );
                  if (picked == null) return;
                  await ref.read(settingsProvider.notifier).update(
                        settings.copyWith(
                          reminders: [
                            ...settings.reminders,
                            ReminderTime(
                              id: IdGenerator.next(),
                              hour: picked.hour,
                              minute: picked.minute,
                            ),
                          ],
                        ),
                      );
                },
              ),
            ],
          ),
        ),
        SectionHeader(title: l10n.habitGoals),
        // Top-aligned so the pair stays level if a label wraps at
        // enlarged text scales.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _GoalField(
                label: '${l10n.waterGoal} (ml)',
                initialValue: settings.waterGoalMl,
                onSave: (value) => ref.read(settingsProvider.notifier).update(
                      settings.copyWith(waterGoalMl: value),
                    ),
              ),
            ),
            const SizedBox(width: DesignTokens.spaceSm),
            Expanded(
              child: _GoalField(
                label: l10n.stepGoal,
                initialValue: settings.stepGoal,
                onSave: (value) => ref.read(settingsProvider.notifier).update(
                      settings.copyWith(stepGoal: value),
                    ),
              ),
            ),
          ],
        ),
        SectionHeader(title: l10n.yourData),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(
                  l10n.dataLocalNote,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: Text(l10n.exportData),
                onTap: () => _export(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: Text(l10n.importData),
                onTap: () => _import(context, ref),
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  l10n.resetData,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                onTap: () => _confirmReset(context, ref),
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignTokens.spaceLg),
        Text(
          l10n.disclaimer,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _updateReminder(
    WidgetRef ref,
    AppSettings settings,
    ReminderTime updated,
  ) {
    return ref.read(settingsProvider.notifier).update(
          settings.copyWith(
            reminders: [
              for (final reminder in settings.reminders)
                if (reminder.id == updated.id) updated else reminder,
            ],
          ),
        );
  }

  void _reloadAll(WidgetRef ref) {
    ref.read(settingsProvider.notifier).reload();
    ref.read(profileProvider.notifier).reload();
    ref.read(weightEntriesProvider.notifier).reload();
    ref.read(goalProvider.notifier).reload();
    ref.read(waterEntriesProvider.notifier).reload();
    ref.read(activityEntriesProvider.notifier).reload();
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final json = ref.read(dataTransferRepositoryProvider).exportJson();
    // sharePositionOrigin is required on iPad (popover anchor) and
    // harmless elsewhere; omitting it throws on iPad.
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final path = await writeTempFile('weight-manager-export.json', json);
    if (path == null) {
      // Web: no temp-file access — share/copy the JSON text instead.
      await Share.share(
        json,
        subject: 'weight-manager-export.json',
        sharePositionOrigin: origin,
      );
      return;
    }
    await Share.shareXFiles(
      [XFile(path, mimeType: 'application/json')],
      subject: 'weight-manager-export.json',
      sharePositionOrigin: origin,
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    final bytes = result?.files.single.bytes;
    if (bytes == null) return; // User cancelled.
    try {
      await ref
          .read(dataTransferRepositoryProvider)
          .importJson(utf8.decode(bytes));
      _reloadAll(ref);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.importSuccess)),
      );
    } on Failure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.importFailed}: ${failure.message}')),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.resetConfirmTitle,
      content: Text(l10n.resetConfirmBody),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(dataTransferRepositoryProvider).resetAll();
    await ref.read(reminderSchedulerProvider).cancelAll();
    _reloadAll(ref);
  }
}

/// Small numeric goal editor that saves on submit / focus loss.
class _GoalField extends StatefulWidget {
  const _GoalField({
    required this.label,
    required this.initialValue,
    required this.onSave,
  });

  final String label;
  final int initialValue;
  final ValueChanged<int> onSave;

  @override
  State<_GoalField> createState() => _GoalFieldState();
}

class _GoalFieldState extends State<_GoalField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed != null && parsed > 0) widget.onSave(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: widget.label),
      onSubmitted: _submit,
      onEditingComplete: () => _submit(_controller.text),
    );
  }
}
