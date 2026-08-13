import 'dart:math' as math;

class CalculationService {
  static const steelDensity = 7.85;

  static double coilWeight({
    required double outsideDiameter,
    required double insideDiameter,
    required double width,
    double density = steelDensity,
  }) {
    if (insideDiameter > outsideDiameter) {
      throw const FormatException(
        'Inside diameter cannot be greater than outside diameter.',
      );
    }
    final outerArea = math.pow(outsideDiameter / 1000, 2) * math.pi / 4;
    final innerArea = math.pow(insideDiameter / 1000, 2) * math.pi / 4;
    return (outerArea - innerArea) * width * density;
  }

  static double weight({
    required double length,
    required double width,
    required double thickness,
    double density = steelDensity,
  }) => length * width * thickness * density / 1000000;

  static double length({
    required double weight,
    required double width,
    required double thickness,
    double density = steelDensity,
  }) => _safeDivide(weight * 1000000, width * thickness * density);

  static double width({
    required double weight,
    required double length,
    required double thickness,
    double density = steelDensity,
  }) => _safeDivide(weight * 1000000, length * thickness * density);

  static double thickness({
    required double weight,
    required double length,
    required double width,
    double density = steelDensity,
  }) => _safeDivide(weight * 1000000, length * width * density);

  static double profileWeight({
    required double crossSectionAreaMm2,
    required double lengthMm,
    double density = steelDensity,
  }) => crossSectionAreaMm2 * lengthMm * density / 1000000;

  static double roofLength(double height, double base) =>
      math.sqrt(height * height + base * base);

  static int ageOn(DateTime birthDate, DateTime onDate) {
    if (birthDate.isAfter(onDate)) {
      throw const FormatException(
        'Date of birth must be on or before the comparison date.',
      );
    }
    var age = onDate.year - birthDate.year;
    final birthdayHasOccurred =
        onDate.month > birthDate.month ||
        (onDate.month == birthDate.month && onDate.day >= birthDate.day);
    if (!birthdayHasOccurred) age--;
    return age;
  }

  static double _safeDivide(double numerator, double denominator) {
    if (denominator == 0) {
      throw const FormatException(
        'All divisor fields must be greater than zero.',
      );
    }
    return numerator / denominator;
  }
}
