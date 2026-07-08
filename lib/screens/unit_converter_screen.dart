import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:the_hundredfold_calc/services/unit_converter_engine.dart';
import 'package:the_hundredfold_calc/theme/app_colors.dart';
import 'package:the_hundredfold_calc/widgets/space_background.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  ConversionCategory _category = ConversionCategory.length;
  late String _fromUnit;
  late String _toUnit;
  final TextEditingController _inputController = TextEditingController();
  String? _result;

  @override
  void initState() {
    super.initState();
    final units = UnitConverterEngine.unitsByCategory[_category]!;
    _fromUnit = units[0];
    _toUnit = units[1];
    _inputController.addListener(_recalculate);
  }

  @override
  void dispose() {
    _inputController.removeListener(_recalculate);
    _inputController.dispose();
    super.dispose();
  }

  void _recalculate() {
    final rawValue = double.tryParse(_inputController.text);
    setState(() {
      if (rawValue == null) {
        _result = null;
        return;
      }
      final converted = UnitConverterEngine.convert(
        category: _category,
        fromUnit: _fromUnit,
        toUnit: _toUnit,
        value: rawValue,
      );
      _result = UnitConverterEngine.formatValue(converted);
    });
  }

  void _onCategoryChanged(ConversionCategory? category) {
    if (category == null) return;
    final units = UnitConverterEngine.unitsByCategory[category]!;
    setState(() {
      _category = category;
      _fromUnit = units[0];
      _toUnit = units[1];
    });
    _recalculate();
  }

  void _onFromUnitChanged(String? unit) {
    if (unit == null) return;
    setState(() => _fromUnit = unit);
    _recalculate();
  }

  void _onToUnitChanged(String? unit) {
    if (unit == null) return;
    setState(() => _toUnit = unit);
    _recalculate();
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
    });
    HapticFeedback.selectionClick();
    _recalculate();
  }

  @override
  Widget build(BuildContext context) {
    final units = UnitConverterEngine.unitsByCategory[_category]!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Unit Converter')),
      body: SpaceBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionLabel('Category'),
                const SizedBox(height: 8),
                _GlassDropdown<ConversionCategory>(
                  value: _category,
                  items: ConversionCategory.values,
                  itemLabel: (category) => category.label,
                  onChanged: _onCategoryChanged,
                  leadingIcon: _categoryIcon(_category),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionLabel('From'),
                          const SizedBox(height: 8),
                          _GlassDropdown<String>(
                            value: _fromUnit,
                            items: units,
                            itemLabel: (unit) => unit,
                            onChanged: _onFromUnitChanged,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: _SwapButton(onPressed: _swapUnits),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionLabel('To'),
                          const SizedBox(height: 8),
                          _GlassDropdown<String>(
                            value: _toUnit,
                            items: units,
                            itemLabel: (unit) => unit,
                            onChanged: _onToUnitChanged,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const _SectionLabel('Value'),
                const SizedBox(height: 8),
                _GlassTextField(controller: _inputController),
                const SizedBox(height: 28),
                const _SectionLabel('Result'),
                const SizedBox(height: 8),
                _ResultPanel(
                  expression: _result != null
                      ? '${_inputController.text} $_fromUnit ='
                      : null,
                  value: _result ?? '—',
                  unit: _result != null ? _toUnit : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(ConversionCategory category) {
    switch (category) {
      case ConversionCategory.length:
        return Icons.straighten;
      case ConversionCategory.weight:
        return Icons.monitor_weight_outlined;
      case ConversionCategory.temperature:
        return Icons.thermostat_outlined;
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class _GlassDropdown<T> extends StatelessWidget {
  const _GlassDropdown({
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.leadingIcon,
  });

  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.panelGlass.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.panelBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.mint.withValues(alpha: 0.08),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.spaceMid,
          borderRadius: BorderRadius.circular(14),
          iconEnabledColor: AppColors.mint,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item,
                child: Row(
                  children: [
                    if (leadingIcon != null) ...[
                      Icon(leadingIcon, size: 18, color: AppColors.mint),
                      const SizedBox(width: 10),
                    ],
                    Text(itemLabel(item)),
                  ],
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _GlassTextField extends StatelessWidget {
  const _GlassTextField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.panelGlass.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.panelBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.mint.withValues(alpha: 0.08),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
        ],
        cursorColor: AppColors.mintBright,
        style: const TextStyle(
          color: AppColors.mintBright,
          fontSize: 22,
          fontWeight: FontWeight.w400,
          letterSpacing: 1,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Enter a value',
          hintStyle: const TextStyle(color: AppColors.textMuted),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.expression,
    required this.value,
    required this.unit,
  });

  final String? expression;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.panelGlass.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.panelBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.mint.withValues(alpha: 0.14),
            blurRadius: 26,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: SizedBox(
              key: ValueKey(expression),
              height: 20,
              child: expression != null
                  ? Text(
                      expression!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.6,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: FittedBox(
              key: ValueKey(value),
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                unit != null ? '$value $unit' : value,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: AppColors.mintBright,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1.2,
                  shadows: [
                    Shadow(
                      color: AppColors.mint.withValues(alpha: 0.5),
                      blurRadius: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A compact icon button that shares the calculator keypad's press-glow
/// language: it scales down and glows brighter while pressed.
class _SwapButton extends StatefulWidget {
  const _SwapButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_SwapButton> createState() => _SwapButtonState();
}

class _SwapButtonState extends State<_SwapButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final glow = _controller.value;
          return Transform.scale(
            scale: 1 - 0.12 * glow,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.operatorButton,
                border: Border.all(
                  color: AppColors.mint.withValues(alpha: 0.4 + 0.4 * glow),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mint.withValues(alpha: 0.15 + 0.35 * glow),
                    blurRadius: 8 + 16 * glow,
                    spreadRadius: glow,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: const Icon(Icons.swap_horiz, color: AppColors.mintBright, size: 22),
      ),
    );
  }
}
