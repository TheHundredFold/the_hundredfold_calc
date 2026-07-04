enum CalculatorOperator { add, subtract, multiply, divide }

/// Pure calculation logic, kept free of any Flutter/UI concerns so it is
/// trivial to unit test in isolation from widget state.
abstract final class CalculatorEngine {
  static double? evaluate(
    String first,
    String second,
    CalculatorOperator operator,
  ) {
    final a = double.tryParse(first);
    final b = double.tryParse(second);
    if (a == null || b == null) return null;

    switch (operator) {
      case CalculatorOperator.add:
        return a + b;
      case CalculatorOperator.subtract:
        return a - b;
      case CalculatorOperator.multiply:
        return a * b;
      case CalculatorOperator.divide:
        if (b == 0) return null;
        return a / b;
    }
  }

  static String formatResult(double value) {
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(8)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  static String operatorSymbol(CalculatorOperator operator) {
    switch (operator) {
      case CalculatorOperator.add:
        return '+';
      case CalculatorOperator.subtract:
        return '−';
      case CalculatorOperator.multiply:
        return '×';
      case CalculatorOperator.divide:
        return '÷';
    }
  }
}
