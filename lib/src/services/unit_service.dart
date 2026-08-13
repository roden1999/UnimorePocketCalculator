import '../models/app_models.dart';

class UnitService {
  static const mmPerInch = 25.4;
  static const kgPerPound = 0.45359237;

  static double lengthToMm(double value, UnitSystem system) =>
      system == UnitSystem.metric ? value : value * mmPerInch;

  static double lengthFromMm(double value, UnitSystem system) =>
      system == UnitSystem.metric ? value : value / mmPerInch;

  static double weightToKg(double value, UnitSystem system) =>
      system == UnitSystem.metric ? value : value * kgPerPound;

  static double weightFromKg(double value, UnitSystem system) =>
      system == UnitSystem.metric ? value : value / kgPerPound;

  static String lengthUnit(UnitSystem system) =>
      system == UnitSystem.metric ? 'mm' : 'in';

  static String weightUnit(UnitSystem system) =>
      system == UnitSystem.metric ? 'kg' : 'lb';

  static String areaUnit(UnitSystem system) =>
      system == UnitSystem.metric ? 'm²' : 'ft²';

  static double areaFromSquareMm(double value, UnitSystem system) =>
      system == UnitSystem.metric ? value / 1000000 : value / 92903.04;
}
