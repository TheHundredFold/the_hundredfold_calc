import 'package:flutter/widgets.dart';
import 'package:the_hundredfold_calc/models/calculation_entry.dart';
import 'package:the_hundredfold_calc/services/calculator_engine.dart';

/// Holds calculator state and an editable expression field so the user can
/// place a caret and revise input without clearing everything.
class CalculatorController extends ChangeNotifier {
  CalculatorController() {
    expressionController.addListener(_onExpressionTextChanged);
    expressionFocus.addListener(_onExpressionFocusChanged);
  }

  final TextEditingController expressionController = TextEditingController();
  final FocusNode expressionFocus = FocusNode();

  /// Bottom line — only populated after "=".
  String _result = '';
  bool _justEvaluated = false;
  bool _syncingExpression = false;

  final List<CalculationEntry> _history = [];

  /// Bottom readout: empty until equals produces a result.
  String get display => _result;

  List<CalculationEntry> get history => List.unmodifiable(_history);

  void _onExpressionTextChanged() {
    if (_syncingExpression) return;
    if (_justEvaluated || _result.isNotEmpty) {
      _justEvaluated = false;
      _result = '';
      notifyListeners();
    }
  }

  void _onExpressionFocusChanged() {
    // Tapping the expression to place a caret means the user wants to edit,
    // not start a brand-new calculation on the next key.
    if (expressionFocus.hasFocus && _justEvaluated) {
      _justEvaluated = false;
    }
  }

  void _setExpression(String text, {int? caret}) {
    _syncingExpression = true;
    expressionController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: (caret ?? text.length).clamp(0, text.length),
      ),
    );
    _syncingExpression = false;
  }

  void insert(String chunk) {
    if (_justEvaluated) {
      _result = '';
      _justEvaluated = false;
      _setExpression(chunk);
      notifyListeners();
      return;
    }

    final value = expressionController.value;
    final text = value.text;
    final start =
        value.selection.isValid ? value.selection.start : text.length;
    final end = value.selection.isValid ? value.selection.end : text.length;
    final newText = text.replaceRange(start, end, chunk);
    _setExpression(newText, caret: start + chunk.length);
    if (_result.isNotEmpty) _result = '';
    notifyListeners();
  }

  void onDigit(String digit) => insert(digit);

  void onDecimal() => insert('.');

  void onOperator(CalculatorOperator operator) {
    final symbol = CalculatorEngine.operatorSymbol(operator);

    if (_justEvaluated) {
      if (_result.isEmpty || _result == 'Error') return;
      _justEvaluated = false;
      final next = '$_result $symbol ';
      _result = '';
      _setExpression(next);
      notifyListeners();
      return;
    }

    insert(' $symbol ');
  }

  void onEquals() {
    final expression = expressionController.text.trim();
    if (expression.isEmpty) return;

    final result = CalculatorEngine.evaluateExpression(expression);
    if (result == null) {
      _result = 'Error';
      _justEvaluated = true;
      notifyListeners();
      return;
    }

    final formattedResult = CalculatorEngine.formatResult(result);

    _history.insert(
      0,
      CalculationEntry(
        expression: expression,
        result: formattedResult,
        timestamp: DateTime.now(),
      ),
    );

    _result = formattedResult;
    _justEvaluated = true;
    // Keep caret at end so the next keypad press can replace or continue.
    _setExpression(expression);
    notifyListeners();
  }

  void onDelete() {
    if (_justEvaluated) {
      _justEvaluated = false;
      _result = '';
      notifyListeners();
    }

    final value = expressionController.value;
    final text = value.text;
    if (text.isEmpty) {
      notifyListeners();
      return;
    }

    var start =
        value.selection.isValid ? value.selection.start : text.length;
    var end = value.selection.isValid ? value.selection.end : text.length;

    if (start != end) {
      final newText = text.replaceRange(start, end, '');
      _setExpression(newText, caret: start);
    } else if (start > 0) {
      final newText = text.replaceRange(start - 1, start, '');
      _setExpression(newText, caret: start - 1);
    }
    notifyListeners();
  }

  void onClear() {
    _syncingExpression = true;
    expressionController.clear();
    _syncingExpression = false;
    _result = '';
    _justEvaluated = false;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    expressionController
      ..removeListener(_onExpressionTextChanged)
      ..dispose();
    expressionFocus.dispose();
    super.dispose();
  }
}
