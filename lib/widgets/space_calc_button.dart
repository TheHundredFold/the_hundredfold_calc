import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:the_hundredfold_calc/theme/app_colors.dart';

/// A calculator key with a soft glassy glow that pulses and pops on press,
/// giving each tap a tactile, "energised" feel that fits the space theme.
class SpaceCalcButton extends StatefulWidget {
  const SpaceCalcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor,
    this.glowColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? glowColor;
  final Color? foregroundColor;

  @override
  State<SpaceCalcButton> createState() => _SpaceCalcButtonState();
}

class _SpaceCalcButtonState extends State<SpaceCalcButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _scale = Tween<double>(begin: 1, end: 0.88).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut, reverseCurve: Curves.elasticOut),
    );
    _glow = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final background = widget.backgroundColor ?? AppColors.digitButton;
    final glowColor = widget.glowColor ?? AppColors.mint;

    return Padding(
      padding: const EdgeInsets.all(5),
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scale.value,
              child: Container(
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: glowColor.withValues(alpha: 0.35 + 0.35 * _glow.value),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: glowColor.withValues(alpha: 0.18 + 0.32 * _glow.value),
                      blurRadius: 8 + 18 * _glow.value,
                      spreadRadius: 1 * _glow.value,
                    ),
                  ],
                ),
                child: child,
              ),
            );
          },
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: widget.foregroundColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
