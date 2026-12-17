/// Unit system preference. All data is stored canonically in metric
/// (kilograms, centimetres, millilitres); imperial is a display concern only.
enum UnitSystem { metric, imperial }

/// Pure conversions + display formatting. No state, fully unit-testable.
abstract final class UnitConverter {
  static const double kgPerLb = 0.45359237;
  static const double cmPerInch = 2.54;
  static const double mlPerFlOz = 29.5735;

  static double kgToLb(double kg) => kg / kgPerLb;
  static double lbToKg(double lb) => lb * kgPerLb;

  static double cmToInches(double cm) => cm / cmPerInch;
  static double inchesToCm(double inches) => inches * cmPerInch;

  /// Splits centimetres into whole feet + remaining inches.
  static ({int feet, double inches}) cmToFeetInches(double cm) {
    final totalInches = cmToInches(cm);
    final feet = totalInches ~/ 12;
    return (feet: feet, inches: totalInches - feet * 12);
  }

  static double feetInchesToCm(int feet, double inches) =>
      inchesToCm(feet * 12 + inches);

  static double mlToFlOz(double ml) => ml / mlPerFlOz;

  // ---- Display formatting -------------------------------------------------

  static String weightUnit(UnitSystem system) =>
      system == UnitSystem.metric ? 'kg' : 'lb';

  /// e.g. "72.4 kg" or "159.6 lb"
  static String formatWeight(double kg, UnitSystem system) {
    final value = system == UnitSystem.metric ? kg : kgToLb(kg);
    return '${value.toStringAsFixed(1)} ${weightUnit(system)}';
  }

  /// Signed change, e.g. "-0.8 kg" / "+1.2 lb" / "0.0 kg"
  static String formatWeightChange(double deltaKg, UnitSystem system) {
    final value = system == UnitSystem.metric ? deltaKg : kgToLb(deltaKg);
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(1)} ${weightUnit(system)}';
  }

  /// e.g. "175 cm" or "5′ 9″"
  static String formatHeight(double cm, UnitSystem system) {
    if (system == UnitSystem.metric) return '${cm.round()} cm';
    final parts = cmToFeetInches(cm);
    return '${parts.feet}′ ${parts.inches.round()}″';
  }

  /// e.g. "1.25 L" or "42 fl oz"
  static String formatWater(int ml, UnitSystem system) {
    if (system == UnitSystem.metric) {
      return ml >= 1000
          ? '${(ml / 1000).toStringAsFixed(2)} L'
          : '$ml ml';
    }
    return '${mlToFlOz(ml.toDouble()).round()} fl oz';
  }

  /// Converts a user-entered weight in the active unit system to kilograms.
  static double weightInputToKg(double input, UnitSystem system) =>
      system == UnitSystem.metric ? input : lbToKg(input);

  /// Converts stored kilograms to the value shown in an input field.
  static double kgToWeightInput(double kg, UnitSystem system) =>
      system == UnitSystem.metric ? kg : kgToLb(kg);
}
