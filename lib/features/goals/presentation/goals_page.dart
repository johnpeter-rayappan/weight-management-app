import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/entities/goal.dart';
import '../../../domain/services/goal_service.dart';
import '../../../domain/services/health_calculator.dart';
import '../../../domain/services/stats_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/atoms/app_button.dart';
import '../../../shared/widgets/atoms/app_text_field.dart';
import '../../../shared/widgets/atoms/section_header.dart';
import '../../../shared/widgets/molecules/app_date_field.dart';
import '../../../shared/widgets/organisms/goal_progress_card.dart';
import '../../../shared/widgets/templates/adaptive_page.dart';

/// Goal setting and pace guidance. Entirely optional — the app is fully
/// usable without a goal.
class GoalsPage extends ConsumerStatefulWidget {
  const GoalsPage({super.key});

  @override
  ConsumerState<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends ConsumerState<GoalsPage> {
  final _formKey = GlobalKey<FormState>();
  final _targetController = TextEditingController();
  DateTime? _targetDate;
  bool _initialized = false;

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  void _initializeFromGoal(Goal? goal, UnitSystem unitSystem) {
    if (_initialized) return;
    _initialized = true;
    if (goal != null) {
      _targetController.text =
          UnitConverter.kgToWeightInput(goal.targetWeightKg, unitSystem)
              .toStringAsFixed(1);
      _targetDate = goal.targetDate;
    } else {
      _targetDate = DateTime.now().add(const Duration(days: 90));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _targetDate == null) return;
    final unitSystem = ref.read(unitSystemProvider);
    final parsed =
        double.parse(_targetController.text.trim().replaceAll(',', '.'));
    final targetKg = UnitConverter.weightInputToKg(parsed, unitSystem);
    final existing = ref.read(goalProvider);
    final latestKg = ref.read(latestWeightKgProvider);

    final goal = Goal(
      targetWeightKg: targetKg,
      targetDate: _targetDate!,
      // Keep the original start snapshot when editing an existing goal.
      startWeightKg: existing?.startWeightKg ?? latestKg ?? targetKg,
      startDate: existing?.startDate ?? DateTime.now(),
    );
    await ref.read(goalProvider.notifier).save(goal);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).save)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goal = ref.watch(goalProvider);
    final latestKg = ref.watch(latestWeightKgProvider);
    final profile = ref.watch(profileProvider);
    final unitSystem = ref.watch(unitSystemProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    _initializeFromGoal(goal, unitSystem);

    final requiredRate = (goal != null && latestKg != null)
        ? GoalService.requiredWeeklyRateKg(goal, latestKg)
        : null;
    final observedRate =
        StatsService.observedWeeklyRateKg(ref.watch(weightEntriesProvider));
    final projected = (goal != null && latestKg != null && observedRate != null)
        ? GoalService.projectedDate(goal, latestKg, observedRate)
        : null;

    return AdaptivePage(
      children: [
        if (goal == null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(l10n.noGoalYet),
              subtitle: Text(l10n.noGoalHint),
            ),
          )
        else if (latestKg != null)
          GoalProgressCard(
            goal: goal,
            currentWeightKg: latestKg,
            unitSystem: unitSystem,
          ),
        SectionHeader(title: goal == null ? l10n.setGoal : l10n.updateGoal),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _targetController,
                label: l10n.targetWeight,
                suffixText: UnitConverter.weightUnit(unitSystem),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  final parsed = double.tryParse(
                    (value ?? '').trim().replaceAll(',', '.'),
                  );
                  return (parsed == null || parsed <= 0)
                      ? l10n.invalidWeight
                      : null;
                },
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              // Field-styled date selector: same height/radius as
              // the target-weight field above, full width.
              AppDateField(
                label: l10n.targetDate,
                value: _targetDate == null
                    ? '—'
                    : DateHelpers.formatDay(_targetDate!, locale),
                icon: Icons.calendar_today_outlined,
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _targetDate ?? now.add(const Duration(days: 90)),
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365 * 5)),
                  );
                  if (picked != null) setState(() => _targetDate = picked);
                },
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              AppButton(
                label: goal == null ? l10n.setGoal : l10n.updateGoal,
                icon: Icons.flag,
                expand: true,
                onPressed: _save,
              ),
              if (goal != null) ...[
                const SizedBox(height: DesignTokens.spaceSm),
                AppButton(
                  label: l10n.removeGoal,
                  filled: false,
                  expand: true,
                  onPressed: () => ref.read(goalProvider.notifier).clear(),
                ),
              ],
            ],
          ),
        ),
        if (requiredRate != null) ...[
          SectionHeader(title: l10n.requiredPace),
          Card(
            child: ListTile(
              leading: const Icon(Icons.speed_outlined),
              title: Text(
                '${UnitConverter.formatWeightChange(requiredRate, unitSystem)}'
                '${l10n.perWeek}',
              ),
              subtitle: Text(switch (GoalService.assessPace(requiredRate)) {
                PaceAssessment.tooSlow => l10n.slowPace,
                PaceAssessment.safe => l10n.safePace,
                PaceAssessment.aggressive => l10n.aggressivePace,
                PaceAssessment.unsafe => l10n.unsafePace,
              }),
            ),
          ),
        ],
        if (projected != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_outlined),
              title: Text(l10n.projectedDate),
              subtitle: Text(DateHelpers.formatDay(projected, locale)),
            ),
          ),
        // Calorie guidance only when the optional profile exists.
        if (profile != null && latestKg != null && requiredRate != null) ...[
          SectionHeader(title: l10n.calorieTarget),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restaurant_outlined),
              title: Text(
                '${HealthCalculator.calorieTarget(tdeeKcal: HealthCalculator.tdee(weightKg: latestKg, profile: profile), weeklyChangeKg: requiredRate, sex: profile.sex).round()} kcal',
              ),
              subtitle: Text(
                '${l10n.tdee}: '
                '${HealthCalculator.tdee(weightKg: latestKg, profile: profile).round()} kcal · '
                '${l10n.bmr}: '
                '${HealthCalculator.bmr(weightKg: latestKg, heightCm: profile.heightCm, ageYears: profile.age, sex: profile.sex).round()} kcal',
              ),
            ),
          ),
        ],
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
}
