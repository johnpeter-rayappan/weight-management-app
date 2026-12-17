import 'package:flutter_test/flutter_test.dart';
import 'package:weight_management_app/core/utils/unit_converter.dart';

void main() {
  group('UnitConverter', () {
    test('kg ↔ lb round trip', () {
      expect(UnitConverter.lbToKg(UnitConverter.kgToLb(72.5)),
          closeTo(72.5, 1e-9));
      expect(UnitConverter.kgToLb(1), closeTo(2.20462, 0.00001));
    });

    test('cm ↔ feet/inches', () {
      final parts = UnitConverter.cmToFeetInches(175);
      expect(parts.feet, 5);
      expect(parts.inches, closeTo(8.9, 0.05));
      expect(
        UnitConverter.feetInchesToCm(parts.feet, parts.inches),
        closeTo(175, 1e-9),
      );
    });

    test('weight formatting per unit system', () {
      expect(UnitConverter.formatWeight(72.44, UnitSystem.metric), '72.4 kg');
      expect(
        UnitConverter.formatWeight(72.44, UnitSystem.imperial),
        '159.7 lb',
      );
    });

    test('signed change formatting', () {
      expect(
        UnitConverter.formatWeightChange(-0.8, UnitSystem.metric),
        '-0.8 kg',
      );
      expect(
        UnitConverter.formatWeightChange(0.5, UnitSystem.metric),
        '+0.5 kg',
      );
      expect(
        UnitConverter.formatWeightChange(0, UnitSystem.metric),
        '0.0 kg',
      );
    });

    test('input conversion respects unit system', () {
      expect(UnitConverter.weightInputToKg(70, UnitSystem.metric), 70);
      expect(
        UnitConverter.weightInputToKg(154.32, UnitSystem.imperial),
        closeTo(70, 0.01),
      );
    });
  });
}
