import 'package:flutter_test/flutter_test.dart';
import 'package:unimore_pocket_calculator/src/services/calculation_service.dart';

void main() {
  group('metal calculations', () {
    test('weight and inverse dimensions are consistent', () {
      final weight = CalculationService.weight(
        length: 6000,
        width: 1200,
        thickness: 0.5,
      );
      expect(weight, closeTo(28.26, 0.0001));
      expect(
        CalculationService.length(weight: weight, width: 1200, thickness: 0.5),
        closeTo(6000, 0.0001),
      );
      expect(
        CalculationService.width(weight: weight, length: 6000, thickness: 0.5),
        closeTo(1200, 0.0001),
      );
      expect(
        CalculationService.thickness(weight: weight, length: 6000, width: 1200),
        closeTo(0.5, 0.0001),
      );
    });

    test('zero divisor is rejected', () {
      expect(
        () => CalculationService.length(weight: 1, width: 0, thickness: 1),
        throwsFormatException,
      );
    });

    test('coil weight rejects an inverted diameter', () {
      expect(
        () => CalculationService.coilWeight(
          outsideDiameter: 500,
          insideDiameter: 600,
          width: 1000,
        ),
        throwsFormatException,
      );
    });
  });

  group('date and roof calculations', () {
    test('age accounts for whether the birthday occurred', () {
      final birth = DateTime(2000, 10, 20);
      expect(CalculationService.ageOn(birth, DateTime(2026, 10, 19)), 25);
      expect(CalculationService.ageOn(birth, DateTime(2026, 10, 20)), 26);
    });

    test('roof length uses Pythagorean theorem', () {
      expect(CalculationService.roofLength(3, 4), 5);
    });
  });
}
