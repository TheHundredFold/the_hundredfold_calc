import 'package:flutter/material.dart';
import 'package:the_hundredfold_calc/screens/calculator_screen.dart';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}
