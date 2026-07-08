/// Supported unit conversion categories.
enum ConversionCategory { length, weight, temperature }

extension ConversionCategoryLabel on ConversionCategory {
  String get label {
    switch (this) {
      case ConversionCategory.length:
        return 'Length';
      case ConversionCategory.weight:
        return 'Weight';
      case ConversionCategory.temperature:
        return 'Temperature';
    }
  }
}

/// Pure unit-conversion logic, kept free of any Flutter/UI concerns so it
/// mirrors [CalculatorEngine] and stays trivial to unit test in isolation.
abstract final class UnitConverterEngine {
  static const Map<ConversionCategory, List<String>> unitsByCategory = {
    ConversionCategory.length: ['Meters', 'Kilometers', 'Miles', 'Feet'],
    ConversionCategory.weight: ['Kilograms', 'Grams', 'Pounds', 'Ounces'],
    ConversionCategory.temperature: ['Celsius', 'Fahrenheit', 'Kelvin'],
  };

  // Conversion factors expressing how many base units (meters / kilograms)
  // one unit of the given type is worth.
  static const Map<String, double> _lengthToMeters = {
    'Meters': 1,
    'Kilometers': 1000,
    'Miles': 1609.344,
    'Feet': 0.3048,
  };

  static const Map<String, double> _weightToKilograms = {
    'Kilograms': 1,
    'Grams': 0.001,
    'Pounds': 0.45359237,
    'Ounces': 0.028349523125,
  };

  static double convert({
    required ConversionCategory category,
    required String fromUnit,
    required String toUnit,
    required double value,
  }) {
    if (fromUnit == toUnit) return value;

    switch (category) {
      case ConversionCategory.length:
        return _convertViaBase(value, fromUnit, toUnit, _lengthToMeters);
      case ConversionCategory.weight:
        return _convertViaBase(value, fromUnit, toUnit, _weightToKilograms);
      case ConversionCategory.temperature:
        return _convertTemperature(value, fromUnit, toUnit);
    }
  }

  static double _convertViaBase(
    double value,
    String fromUnit,
    String toUnit,
    Map<String, double> factorsToBase,
  ) {
    final baseValue = value * factorsToBase[fromUnit]!;
    return baseValue / factorsToBase[toUnit]!;
  }

  static double _convertTemperature(double value, String fromUnit, String toUnit) {
    final celsius = _toCelsius(value, fromUnit);
    return _fromCelsius(celsius, toUnit);
  }

  static double _toCelsius(double value, String unit) {
    switch (unit) {
      case 'Celsius':
        return value;
      case 'Fahrenheit':
        return (value - 32) * 5 / 9;
      case 'Kelvin':
        return value - 273.15;
      default:
        throw ArgumentError('Unknown temperature unit: $unit');
    }
  }

  static double _fromCelsius(double celsius, String unit) {
    switch (unit) {
      case 'Celsius':
        return celsius;
      case 'Fahrenheit':
        return celsius * 9 / 5 + 32;
      case 'Kelvin':
        return celsius + 273.15;
      default:
        throw ArgumentError('Unknown temperature unit: $unit');
    }
  }

  static String formatValue(double value) {
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(6)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
}
