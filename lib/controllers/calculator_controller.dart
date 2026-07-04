import 'package:flutter/foundation.dart';
import 'package:the_hundredfold_calc/models/calculation_entry.dart';
import 'package:the_hundredfold_calc/services/calculator_engine.dart';

/// Holds all calculator state (current display, pending operation, and
/// history) and exposes intent methods for the UI to call. Keeping this
/// separate from the widget tree makes the screen a thin presentation layer.
class CalculatorController extends ChangeNotifier {
  String _display = '0';
  String? _storedOperand;
  CalculatorOperator? _pendingOperator;
  bool _waitingForOperand = false;
  final List<CalculationEntry> _history = [];

  String get display => _display;
  List<CalculationEntry> get history => List.unmodifiable(_history);

  String? get expressionLine {
    if (_storedOperand == null || _pendingOperator == null) return null;
    final symbol = CalculatorEngine.operatorSymbol(_pendingOperator!);
    if (_waitingForOperand) {
      return '$_storedOperand $symbol';
    }
    return '$_storedOperand $symbol $_display';
  }

  void onDigit(String digit) {
    if (_waitingForOperand || _display == '0') {
      _display = digit;
      _waitingForOperand = false;
    } else {
      _display += digit;
    }
    notifyListeners();
  }

  void onDecimal() {
    if (_waitingForOperand) {
      _display = '0.';
      _waitingForOperand = false;
      notifyListeners();
      return;
    }
    if (!_display.contains('.')) {
      _display += '.';
      notifyListeners();
    }
  }

  void onOperator(CalculatorOperator operator) {
    if (_storedOperand != null &&
        _pendingOperator != null &&
        !_waitingForOperand) {
      final result = CalculatorEngine.evaluate(
        _storedOperand!,
        _display,
        _pendingOperator!,
      );
      if (result != null) {
        _display = CalculatorEngine.formatResult(result);
        _storedOperand = _display;
      }
    } else {
      _storedOperand = _display;
    }
    _pendingOperator = operator;
    _waitingForOperand = true;
    notifyListeners();
  }

  void onEquals() {
    if (_storedOperand == null || _pendingOperator == null) return;

    final first = _storedOperand!;
    final second = _display;
    final operator = _pendingOperator!;

    final result = CalculatorEngine.evaluate(first, second, operator);
    if (result == null) {
      _display = 'Error';
      _resetPendingState();
      notifyListeners();
      return;
    }

    final expression =
        '$first ${CalculatorEngine.operatorSymbol(operator)} $second';
    final formattedResult = CalculatorEngine.formatResult(result);

    _history.insert(
      0,
      CalculationEntry(
        expression: expression,
        result: formattedResult,
        timestamp: DateTime.now(),
      ),
    );
    _display = formattedResult;
    _storedOperand = null;
    _pendingOperator = null;
    _waitingForOperand = true;
    notifyListeners();
  }

  void onDelete() {
    if (_display == 'Error') {
      _display = '0';
      notifyListeners();
      return;
    }
    final isNegativeSingleDigit =
        _display.length == 2 && _display.startsWith('-');
    if (_display.length <= 1 || isNegativeSingleDigit) {
      _display = '0';
    } else {
      _display = _display.substring(0, _display.length - 1);
    }
    notifyListeners();
  }

  void onClear() {
    _display = '0';
    _resetPendingState();
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  void _resetPendingState() {
    _storedOperand = null;
    _pendingOperator = null;
    _waitingForOperand = false;
  }
}
