class CalculationEntry {
  const CalculationEntry({
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  final String expression;
  final String result;
  final DateTime timestamp;

  String get displayText => '$expression = $result';
}
