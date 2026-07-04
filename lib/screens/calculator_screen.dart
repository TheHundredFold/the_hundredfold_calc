import 'package:flutter/material.dart';
import 'package:the_hundredfold_calc/models/calculation_entry.dart';
import 'package:the_hundredfold_calc/screens/history_screen.dart';

enum _Operator { add, subtract, multiply, divide }

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String? _storedOperand;
  _Operator? _pendingOperator;
  bool _waitingForOperand = false;
  final List<CalculationEntry> _history = [];

  void _updateDisplay(String value) {
    setState(() => _display = value);
  }

  void _onDigit(String digit) {
    setState(() {
      if (_waitingForOperand || _display == '0') {
        _display = digit;
        _waitingForOperand = false;
      } else {
        _display += digit;
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (_waitingForOperand) {
        _display = '0.';
        _waitingForOperand = false;
        return;
      }
      if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _onOperator(_Operator operator) {
    setState(() {
      if (_storedOperand != null &&
          _pendingOperator != null &&
          !_waitingForOperand) {
        final result = _calculate(
          _storedOperand!,
          _display,
          _pendingOperator!,
        );
        if (result != null) {
          _display = _formatResult(result);
          _storedOperand = _display;
        }
      } else {
        _storedOperand = _display;
      }
      _pendingOperator = operator;
      _waitingForOperand = true;
    });
  }

  void _onEquals() {
    if (_storedOperand == null || _pendingOperator == null) return;

    final first = _storedOperand!;
    final second = _display;
    final operator = _pendingOperator!;

    final result = _calculate(first, second, operator);
    if (result == null) {
      _updateDisplay('Error');
      _resetCalculationState();
      return;
    }

    final operatorSymbol = _operatorSymbol(operator);
    final expression = '$first $operatorSymbol $second';
    final formattedResult = _formatResult(result);

    setState(() {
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
    });
  }

  void _onDelete() {
    setState(() {
      if (_display == 'Error') {
        _display = '0';
        return;
      }
      if (_display.length <= 1 || (_display.length == 2 && _display.startsWith('-'))) {
        _display = '0';
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _storedOperand = null;
      _pendingOperator = null;
      _waitingForOperand = false;
    });
  }

  void _clearHistory() {
    setState(() => _history.clear());
  }

  void _resetCalculationState() {
    _storedOperand = null;
    _pendingOperator = null;
    _waitingForOperand = false;
  }

  double? _calculate(String first, String second, _Operator operator) {
    final a = double.tryParse(first);
    final b = double.tryParse(second);
    if (a == null || b == null) return null;

    switch (operator) {
      case _Operator.add:
        return a + b;
      case _Operator.subtract:
        return a - b;
      case _Operator.multiply:
        return a * b;
      case _Operator.divide:
        if (b == 0) return null;
        return a / b;
    }
  }

  String _formatResult(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(8)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  String _operatorSymbol(_Operator operator) {
    switch (operator) {
      case _Operator.add:
        return '+';
      case _Operator.subtract:
        return '−';
      case _Operator.multiply:
        return '×';
      case _Operator.divide:
        return '÷';
    }
  }

  String? get _expressionLine {
    if (_storedOperand == null || _pendingOperator == null) return null;
    final symbol = _operatorSymbol(_pendingOperator!);
    if (_waitingForOperand) {
      return '$_storedOperand $symbol';
    }
    return '$_storedOperand $symbol $_display';
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => HistoryScreen(
          history: _history,
          onClearHistory: _clearHistory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expressionLine = _expressionLine;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('TheHundredFold Calc'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E1E1E),
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: _openHistory,
            icon: Badge(
              isLabelVisible: _history.isNotEmpty,
              label: Text('${_history.length}'),
              child: const Icon(Icons.history),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _CalculatorDisplay(
                expression: expressionLine,
                value: _display,
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: _CalcButton(label: 'C', onPressed: _onClear, backgroundColor: const Color(0xFF5C2B2B))),
                          Expanded(child: _CalcButton(label: '⌫', onPressed: _onDelete, backgroundColor: const Color(0xFF3D3D3D))),
                          Expanded(child: _CalcButton(label: '÷', onPressed: () => _onOperator(_Operator.divide), backgroundColor: const Color(0xFF2E7D32))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: _CalcButton(label: '7', onPressed: () => _onDigit('7'))),
                          Expanded(child: _CalcButton(label: '8', onPressed: () => _onDigit('8'))),
                          Expanded(child: _CalcButton(label: '9', onPressed: () => _onDigit('9'))),
                          Expanded(child: _CalcButton(label: '×', onPressed: () => _onOperator(_Operator.multiply), backgroundColor: const Color(0xFF2E7D32))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: _CalcButton(label: '4', onPressed: () => _onDigit('4'))),
                          Expanded(child: _CalcButton(label: '5', onPressed: () => _onDigit('5'))),
                          Expanded(child: _CalcButton(label: '6', onPressed: () => _onDigit('6'))),
                          Expanded(child: _CalcButton(label: '−', onPressed: () => _onOperator(_Operator.subtract), backgroundColor: const Color(0xFF2E7D32))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: _CalcButton(label: '1', onPressed: () => _onDigit('1'))),
                          Expanded(child: _CalcButton(label: '2', onPressed: () => _onDigit('2'))),
                          Expanded(child: _CalcButton(label: '3', onPressed: () => _onDigit('3'))),
                          Expanded(child: _CalcButton(label: '+', onPressed: () => _onOperator(_Operator.add), backgroundColor: const Color(0xFF2E7D32))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _CalcButton(label: '0', onPressed: () => _onDigit('0')),
                          ),
                          Expanded(child: _CalcButton(label: '.', onPressed: _onDecimal)),
                          Expanded(child: _CalcButton(label: '=', onPressed: _onEquals, backgroundColor: const Color(0xFF388E3C))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorDisplay extends StatelessWidget {
  const _CalculatorDisplay({
    required this.expression,
    required this.value,
  });

  final String? expression;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2E7D32).withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (expression != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                expression!,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white54,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'monospace',
                  letterSpacing: 1,
                ),
              ),
            ),
          if (expression != null) const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.w300,
                fontFamily: 'monospace',
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalcButton extends StatelessWidget {
  const _CalcButton({
    required this.label,
    required this.onPressed,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: backgroundColor ?? const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
