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

  /// Evaluates a full expression left-to-right (same order as chained keypad ops).
  static double? evaluateExpression(String input) {
    final tokens = _tokenize(input);
    if (tokens == null || tokens.isEmpty) return null;

    final initial = double.tryParse(tokens.first);
    if (initial == null) return null;
    var value = initial;

    var i = 1;
    while (i + 1 < tokens.length) {
      final op = tokens[i];
      final next = double.tryParse(tokens[i + 1]);
      if (next == null) return null;

      switch (op) {
        case '+':
          value += next;
        case '-':
          value -= next;
        case '*':
          value *= next;
        case '/':
          if (next == 0) return null;
          value /= next;
        default:
          return null;
      }
      i += 2;
    }

    // Trailing operator or leftover token means the expression is incomplete.
    if (i != tokens.length) return null;
    return value;
  }

  static List<String>? _tokenize(String input) {
    final raw = input.trim();
    if (raw.isEmpty) return null;

    final tokens = <String>[];
    final number = StringBuffer();

    bool isOperator(String c) =>
        c == '+' || c == '-' || c == '−' || c == '×' || c == 'x' ||
        c == 'X' || c == '*' || c == '÷' || c == '/';

    String normalizeOp(String c) {
      switch (c) {
        case '+':
          return '+';
        case '-':
        case '−':
          return '-';
        case '×':
        case 'x':
        case 'X':
        case '*':
          return '*';
        case '÷':
        case '/':
          return '/';
        default:
          return c;
      }
    }

    for (var i = 0; i < raw.length; i++) {
      final c = raw[i];
      if (c == ' ') continue;

      if (isOperator(c)) {
        final isUnaryMinus = (c == '-' || c == '−') &&
            number.isEmpty &&
            (tokens.isEmpty ||
                tokens.last == '+' ||
                tokens.last == '-' ||
                tokens.last == '*' ||
                tokens.last == '/');

        if (isUnaryMinus) {
          number.write('-');
          continue;
        }

        if (number.isNotEmpty) {
          tokens.add(number.toString());
          number.clear();
        } else if (tokens.isEmpty ||
            tokens.last == '+' ||
            tokens.last == '-' ||
            tokens.last == '*' ||
            tokens.last == '/') {
          // Consecutive operators without a number — invalid.
          return null;
        }
        tokens.add(normalizeOp(c));
        continue;
      }

      if ((c.compareTo('0') >= 0 && c.compareTo('9') <= 0) || c == '.') {
        number.write(c);
        continue;
      }

      return null;
    }

    if (number.isNotEmpty) {
      tokens.add(number.toString());
    }
    return tokens;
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
