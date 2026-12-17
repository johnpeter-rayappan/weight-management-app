import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/atoms/app_button.dart';
import '../../../shared/widgets/atoms/app_text_field.dart';
import '../../../shared/widgets/molecules/app_date_field.dart';
import '../../../shared/widgets/templates/adaptive_page.dart';

/// Optional profile form. Height/age/sex/activity only power BMI and
/// calorie estimates — nothing in the app is gated behind this screen.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _heightCmController = TextEditingController();
  final _feetController = TextEditingController();
  final _inchesController = TextEditingController();

  UnitSystem _unitSystem = UnitSystem.metric;
  Sex _sex = Sex.female;
  ActivityLevel _activityLevel = ActivityLevel.lightlyActive;
  DateTime _dateOfBirth = DateTime(1990);
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _heightCmController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    super.dispose();
  }

  void _initialize(UserProfile? profile) {
    if (_initialized) return;
    _initialized = true;
    if (profile == null) return;
    _nameController.text = profile.displayName;
    _unitSystem = profile.unitSystem;
    _sex = profile.sex;
    _activityLevel = profile.activityLevel;
    _dateOfBirth = profile.dateOfBirth;
    _heightCmController.text = profile.heightCm.round().toString();
    final parts = UnitConverter.cmToFeetInches(profile.heightCm);
    _feetController.text = parts.feet.toString();
    _inchesController.text = parts.inches.round().toString();
  }

  double? _heightCm() {
    if (_unitSystem == UnitSystem.metric) {
      return double.tryParse(_heightCmController.text.trim());
    }
    final feet = int.tryParse(_feetController.text.trim());
    final inches = double.tryParse(_inchesController.text.trim());
    if (feet == null || inches == null) return null;
    return UnitConverter.feetInchesToCm(feet, inches);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final heightCm = _heightCm();
    if (heightCm == null) return;
    await ref.read(profileProvider.notifier).save(
          UserProfile(
            heightCm: heightCm,
            dateOfBirth: _dateOfBirth,
            sex: _sex,
            activityLevel: _activityLevel,
            unitSystem: _unitSystem,
            displayName: _nameController.text.trim(),
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).profileSaved)),
    );
  }

  String _activityLabel(AppLocalizations l10n, ActivityLevel level) =>
      switch (level) {
        ActivityLevel.sedentary => l10n.sedentary,
        ActivityLevel.lightlyActive => l10n.lightlyActive,
        ActivityLevel.moderatelyActive => l10n.moderatelyActive,
        ActivityLevel.veryActive => l10n.veryActive,
        ActivityLevel.athlete => l10n.athlete,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    _initialize(ref.watch(profileProvider));

    return AdaptivePage(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.profile),
            subtitle: Text(l10n.optionalProfileHint),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _nameController,
                label: l10n.displayName,
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              Text(l10n.units, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: DesignTokens.spaceSm),
              SegmentedButton<UnitSystem>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: UnitSystem.metric,
                    label: Text(
                      l10n.metric,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: UnitSystem.imperial,
                    label: Text(
                      l10n.imperial,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_unitSystem},
                onSelectionChanged: (selection) =>
                    setState(() => _unitSystem = selection.first),
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              if (_unitSystem == UnitSystem.metric)
                AppTextField(
                  controller: _heightCmController,
                  label: l10n.height,
                  suffixText: 'cm',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      double.tryParse((value ?? '').trim()) == null
                          ? l10n.invalidWeight
                          : null,
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _feetController,
                        label: '${l10n.height} (ft)',
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            int.tryParse((value ?? '').trim()) == null
                                ? l10n.invalidWeight
                                : null,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Expanded(
                      child: AppTextField(
                        controller: _inchesController,
                        label: '${l10n.height} (in)',
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            double.tryParse((value ?? '').trim()) == null
                                ? l10n.invalidWeight
                                : null,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: DesignTokens.spaceMd),
              AppDateField(
                label: l10n.dateOfBirth,
                value: DateHelpers.formatDay(_dateOfBirth, locale),
                icon: Icons.calendar_today_outlined,
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dateOfBirth,
                    firstDate: DateTime(now.year - 120),
                    lastDate: now,
                  );
                  if (picked != null) {
                    setState(() => _dateOfBirth = picked);
                  }
                },
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              Text(l10n.sex, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: DesignTokens.spaceSm),
              SegmentedButton<Sex>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: Sex.female,
                    label: Text(
                      l10n.female,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: Sex.male,
                    label: Text(
                      l10n.male,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_sex},
                onSelectionChanged: (selection) =>
                    setState(() => _sex = selection.first),
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              DropdownButtonFormField<ActivityLevel>(
                // ignore: deprecated_member_use
                value: _activityLevel,
                decoration: InputDecoration(labelText: l10n.activityLevel),
                items: [
                  for (final level in ActivityLevel.values)
                    DropdownMenuItem(
                      value: level,
                      child: Text(_activityLabel(l10n, level)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _activityLevel = value);
                  }
                },
              ),
              const SizedBox(height: DesignTokens.spaceLg),
              AppButton(
                label: l10n.saveProfile,
                icon: Icons.save_outlined,
                expand: true,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
