import 'package:flutter/material.dart';
import 'package:the_hundredfold_calc/controllers/calculator_controller.dart';
import 'package:the_hundredfold_calc/screens/history_screen.dart';
import 'package:the_hundredfold_calc/screens/unit_converter_screen.dart';
import 'package:the_hundredfold_calc/services/calculator_engine.dart';
import 'package:the_hundredfold_calc/theme/app_colors.dart';
import 'package:the_hundredfold_calc/widgets/calculator_display.dart';
import 'package:the_hundredfold_calc/widgets/space_background.dart';
import 'package:the_hundredfold_calc/widgets/space_calc_button.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorController _controller = CalculatorController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => HistoryScreen(
          history: _controller.history,
          onClearHistory: _controller.clearHistory,
        ),
      ),
    );
  }

  void _openUnitConverter() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const UnitConverterScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('TheHundredFold Calc'),
        actions: [
          IconButton(
            tooltip: 'Unit Converter',
            onPressed: _openUnitConverter,
            icon: const Icon(Icons.swap_horiz),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => IconButton(
              tooltip: 'History',
              onPressed: _openHistory,
              icon: Badge(
                isLabelVisible: _controller.history.isNotEmpty,
                backgroundColor: AppColors.emerald,
                label: Text('${_controller.history.length}'),
                child: const Icon(Icons.history),
              ),
            ),
          ),
        ],
      ),
      body: SpaceBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Column(
                children: [
                  Expanded(
                    child: CalculatorDisplay(
                      expression: _controller.expressionLine,
                      value: _controller.display,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _KeyPad(controller: _controller),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _KeyPad extends StatelessWidget {
  const _KeyPad({required this.controller});

  final CalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: SpaceCalcButton(
                  label: 'C',
                  onPressed: controller.onClear,
                  backgroundColor: AppColors.destructiveButton,
                  glowColor: AppColors.destructiveGlow,
                ),
              ),
              Expanded(
                child: SpaceCalcButton(
                  label: '⌫',
                  onPressed: controller.onDelete,
                  backgroundColor: AppColors.destructiveButton,
                  glowColor: AppColors.destructiveGlow,
                ),
              ),
              Expanded(
                child: SpaceCalcButton(
                  label: '÷',
                  onPressed: () => controller.onOperator(CalculatorOperator.divide),
                  backgroundColor: AppColors.operatorButton,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(child: SpaceCalcButton(label: '7', onPressed: () => controller.onDigit('7'))),
              Expanded(child: SpaceCalcButton(label: '8', onPressed: () => controller.onDigit('8'))),
              Expanded(child: SpaceCalcButton(label: '9', onPressed: () => controller.onDigit('9'))),
              Expanded(
                child: SpaceCalcButton(
                  label: '×',
                  onPressed: () => controller.onOperator(CalculatorOperator.multiply),
                  backgroundColor: AppColors.operatorButton,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(child: SpaceCalcButton(label: '4', onPressed: () => controller.onDigit('4'))),
              Expanded(child: SpaceCalcButton(label: '5', onPressed: () => controller.onDigit('5'))),
              Expanded(child: SpaceCalcButton(label: '6', onPressed: () => controller.onDigit('6'))),
              Expanded(
                child: SpaceCalcButton(
                  label: '−',
                  onPressed: () => controller.onOperator(CalculatorOperator.subtract),
                  backgroundColor: AppColors.operatorButton,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(child: SpaceCalcButton(label: '1', onPressed: () => controller.onDigit('1'))),
              Expanded(child: SpaceCalcButton(label: '2', onPressed: () => controller.onDigit('2'))),
              Expanded(child: SpaceCalcButton(label: '3', onPressed: () => controller.onDigit('3'))),
              Expanded(
                child: SpaceCalcButton(
                  label: '+',
                  onPressed: () => controller.onOperator(CalculatorOperator.add),
                  backgroundColor: AppColors.operatorButton,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: SpaceCalcButton(label: '0', onPressed: () => controller.onDigit('0')),
              ),
              Expanded(child: SpaceCalcButton(label: '.', onPressed: controller.onDecimal)),
              Expanded(
                child: SpaceCalcButton(
                  label: '=',
                  onPressed: controller.onEquals,
                  backgroundColor: AppColors.equalsButton,
                  foregroundColor: AppColors.spaceDeep,
                  glowColor: AppColors.mintBright,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
