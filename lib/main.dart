import 'package:flutter/material.dart';
import 'package:the_hundredfold_calc/screens/calculator_screen.dart';
import 'package:the_hundredfold_calc/theme/app_theme.dart';

void main() {
  runApp(const TheHundredFoldCalcApp());
}

class TheHundredFoldCalcApp extends StatelessWidget {
  const TheHundredFoldCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TheHundredFold Calc',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const CalculatorScreen(),
    );
  }
}
