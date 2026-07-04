import 'package:flutter/material.dart';
import 'package:the_hundredfold_calc/theme/app_colors.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.mint,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.mint,
        surface: AppColors.spaceMid,
      ),
      scaffoldBackgroundColor: AppColors.spaceDeep,
      fontFamily: 'monospace',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textPrimary,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0x334CE0A0),
      ),
    );
  }
}
