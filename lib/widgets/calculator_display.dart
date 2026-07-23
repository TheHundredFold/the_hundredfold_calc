import 'package:flutter/material.dart';
import 'package:the_hundredfold_calc/theme/app_colors.dart';

/// Two-line readout: editable expression (top-left) and result (bottom-right).
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expressionController,
    required this.expressionFocus,
    required this.value,
  });

  final TextEditingController expressionController;
  final FocusNode expressionFocus;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resultText = value.isEmpty ? ' ' : value;

    final expressionStyle = theme.textTheme.titleMedium?.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.6,
    );

    return Container(
      width: double.infinity,
      height: 132,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.panelGlass.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.panelBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.mint.withValues(alpha: 0.12),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Expression — tap to place caret and edit; keypad inserts at caret.
          SizedBox(
            height: 32,
            child: TextField(
              controller: expressionController,
              focusNode: expressionFocus,
              readOnly: true,
              showCursor: true,
              enableInteractiveSelection: true,
              keyboardType: TextInputType.none,
              textAlign: TextAlign.left,
              style: expressionStyle,
              cursorColor: AppColors.mintBright,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: '0',
                hintStyle: expressionStyle?.copyWith(
                  color: AppColors.textMuted.withValues(alpha: 0.45),
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const Spacer(),
          // Result — bottom-right; only after "=".
          Align(
            alignment: Alignment.centerRight,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: FittedBox(
                key: ValueKey(value),
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  resultText,
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: value.isEmpty
                        ? Colors.transparent
                        : AppColors.mintBright,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.0,
                    shadows: value.isEmpty
                        ? null
                        : [
                            Shadow(
                              color: AppColors.mint.withValues(alpha: 0.5),
                              blurRadius: 18,
                            ),
                          ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
