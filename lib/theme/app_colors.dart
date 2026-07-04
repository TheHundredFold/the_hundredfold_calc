import 'package:flutter/material.dart';

/// Centralized palette for the "soft green space" look: a deep
/// near-black space backdrop paired with glowing mint/emerald accents.
abstract final class AppColors {
  static const Color spaceDeep = Color(0xFF040B08);
  static const Color spaceMid = Color(0xFF0A1912);
  static const Color spaceNebula = Color(0xFF123324);

  static const Color panelGlass = Color(0xFF0E1E17);
  static const Color panelBorder = Color(0x664CE0A0);

  static const Color mint = Color(0xFF6EE7B7);
  static const Color mintBright = Color(0xFF9BFCD4);
  static const Color emerald = Color(0xFF2E7D5A);
  static const Color emeraldDeep = Color(0xFF1B4A36);

  static const Color digitButton = Color(0xFF12261D);
  static const Color operatorButton = Color(0xFF1D4633);
  static const Color equalsButton = Color(0xFF3FBF83);
  static const Color destructiveButton = Color(0xFF3A2320);
  static const Color destructiveGlow = Color(0xFFE0806E);

  static const Color textPrimary = Color(0xFFEAF7F0);
  static const Color textSecondary = Color(0xFFA9C9BA);
  static const Color textMuted = Color(0xFF6C8B7A);

  static const RadialGradient nebulaGlow = RadialGradient(
    colors: [
      Color(0x554CE0A0),
      Color(0x00040B08),
    ],
  );
}
