import 'package:flutter_test/flutter_test.dart';
import 'package:unimore_pocket_calculator/src/models/app_models.dart';
import 'package:unimore_pocket_calculator/src/services/calculation_service.dart';
import 'package:unimore_pocket_calculator/src/services/unit_service.dart';

void main() {
  test('metric and imperial lengths round-trip without changing value', () {
    final inches = UnitService.lengthFromMm(3048, UnitSystem.imperial);
    expect(inches, closeTo(120, 0.0001));
    expect(
      UnitService.lengthToMm(inches, UnitSystem.imperial),
      closeTo(3048, 0.0001),
    );
  });

  test('kilograms and pounds round-trip', () {
    final pounds = UnitService.weightFromKg(100, UnitSystem.imperial);
    expect(pounds, closeTo(220.462, 0.001));
    expect(
      UnitService.weightToKg(pounds, UnitSystem.imperial),
      closeTo(100, 0.0001),
    );
  });

  test('profile calculator applies selected material density', () {
    final steel = CalculationService.profileWeight(
      crossSectionAreaMm2: 1000,
      lengthMm: 6000,
    );
    final aluminum = CalculationService.profileWeight(
      crossSectionAreaMm2: 1000,
      lengthMm: 6000,
      density: 2.70,
    );
    expect(steel, closeTo(47.1, 0.001));
    expect(aluminum, closeTo(16.2, 0.001));
  });
}
