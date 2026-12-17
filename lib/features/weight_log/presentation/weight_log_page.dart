import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../domain/entities/weight_entry.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/atoms/empty_state.dart';
import '../../../shared/widgets/atoms/section_header.dart';
import '../../../shared/widgets/atoms/stagger_in.dart';
import '../../../shared/widgets/molecules/celebration_overlay.dart';
import '../../../shared/widgets/molecules/confirm_dialog.dart';
import '../../../shared/widgets/molecules/weight_entry_tile.dart';
import 'weight_entry_form.dart';

/// Weight history grouped by day, newest first. Supports multiple
/// timings per day, editing, and deletion.
class WeightLogPage extends ConsumerWidget {
  const WeightLogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(weightEntriesProvider);
    final unitSystem = ref.watch(unitSystemProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (entries.isEmpty) {
      return EmptyState(
        icon: Icons.monitor_weight_outlined,
        title: l10n.noEntriesYet,
        message: l10n.startLogging,
        actionLabel: l10n.addEntry,
        onAction: () => _addEntry(context, ref),
      );
    }

    // Group by calendar day, preserving newest-first order.
    final grouped = <String, List<WeightEntry>>{};
    for (final entry in entries) {
      grouped
          .putIfAbsent(DateHelpers.dayKey(entry.recordedAt), () => [])
          .add(entry);
    }
    final dayKeys = grouped.keys.toList();

    final sizeClass = Breakpoints.of(context);
    final pagePadding = Breakpoints.pagePadding(sizeClass);

    Widget dayCard(int index, {required bool firstRow}) {
      final dayEntries = grouped[dayKeys[index]]!;
      final day = dayEntries.first.recordedAt;
      final title = DateHelpers.isToday(day)
          ? l10n.todaysWeight
          : DateHelpers.formatDay(day, locale);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: title,
            // First-row headers match other pages' top spacing and
            // stay level across both tablet columns.
            topPadding:
                firstRow ? DesignTokens.spaceMd : DesignTokens.spaceLg,
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < dayEntries.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  WeightEntryTile(
                    entry: dayEntries[i],
                    unitSystem: unitSystem,
                    onEdit: () => _editEntry(context, ref, dayEntries[i]),
                    onDelete: () =>
                        _confirmDelete(context, ref, dayEntries[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: DesignTokens.maxDashboardWidth,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Two day-columns on tablet/desktop, one on phones.
                  final columns = sizeClass.isWide ? 2 : 1;
                  const gap = DesignTokens.spaceLg;
                  final columnWidth =
                      (constraints.maxWidth - pagePadding * 2 - gap * (columns - 1)) /
                          columns;
                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      pagePadding,
                      0,
                      pagePadding,
                      // Clear the extended FAB.
                      DesignTokens.spaceXxl + DesignTokens.spaceLg,
                    ),
                    children: [
                      Wrap(
                        spacing: gap,
                        runSpacing: DesignTokens.spaceSm,
                        children: [
                          for (var i = 0; i < dayKeys.length; i++)
                            SizedBox(
                              width: columnWidth,
                              // Cascade in on first load (capped).
                              child: StaggerIn(
                                index: i,
                                child: dayCard(i, firstRow: i < columns),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Positioned(
          right: pagePadding,
          bottom: DesignTokens.spaceMd,
          child: SafeArea(
            child: FloatingActionButton.extended(
              onPressed: () => _addEntry(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l10n.addEntry),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addEntry(BuildContext context, WidgetRef ref) async {
    final result = await WeightEntryForm.show(
      context,
      unitSystem: ref.read(unitSystemProvider),
    );
    if (result == null) return;
    final entriesBefore = ref.read(weightEntriesProvider);
    await ref.read(weightEntriesProvider.notifier).add(
          weightKg: result.weightKg,
          recordedAt: result.recordedAt,
          slot: result.slot,
          note: result.note,
        );
    if (!context.mounted) return;
    final celebration = weightSavedCelebration(
      l10n: AppLocalizations.of(context),
      entriesBefore: entriesBefore,
      entriesAfter: ref.read(weightEntriesProvider),
      goal: ref.read(goalProvider),
    );
    CelebrationOverlay.show(
      context,
      message: celebration.message,
      big: celebration.big,
    );
  }

  Future<void> _editEntry(
    BuildContext context,
    WidgetRef ref,
    WeightEntry entry,
  ) async {
    final result = await WeightEntryForm.show(
      context,
      unitSystem: ref.read(unitSystemProvider),
      existing: entry,
    );
    if (result == null) return;
    await ref.read(weightEntriesProvider.notifier).updateEntry(
          entry.copyWith(
            weightKg: result.weightKg,
            recordedAt: result.recordedAt,
            slot: result.slot,
            note: result.note,
          ),
        );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    WeightEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteConfirmTitle,
      content: Text(l10n.deleteConfirmBody),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed) {
      await ref.read(weightEntriesProvider.notifier).delete(entry.id);
    }
  }
}
