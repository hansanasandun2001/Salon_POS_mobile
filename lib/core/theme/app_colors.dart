import 'package:flutter/material.dart';

/// Color tokens from docs/DESIGN.md §1. Never use raw hex in screens.
class AppColors {
  const AppColors._();

  static const Color plum = Color(0xFF59083C);
  static const Color rose = Color(0xFFD9145A);
  static const Color petal = Color(0xFFFCE7F3);
  static const Color paper = Color(0xFFFFFAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF251827);
  static const Color inkMuted = Color(0xFF6B5A6E);
  static const Color border = Color(0xFFEADCE4);

  static const Color disabledBg = Color(0xFFEADDE5);
  static const Color disabledText = Color(0xFF7A6A78);

  static const Color success = Color(0xFF126649);
  static const Color successBg = Color(0xFFE7F4EE);
  static const Color warning = Color(0xFF9A5B00);
  static const Color warningBg = Color(0xFFFFF1D6);
  static const Color error = Color(0xFFB42318);
  static const Color errorBg = Color(0xFFFEE4E2);

  /// Dashboard gradient pairs (start -> end) for GradientStatCard.
  static const List<Color> gradientBlue = [
    Color(0xFF3B82F6),
    Color(0xFF1D4ED8),
  ];
  static const List<Color> gradientOrange = [
    Color(0xFFFB923C),
    Color(0xFFEA580C),
  ];
  static const List<Color> gradientGreen = [
    Color(0xFF34D399),
    Color(0xFF047857),
  ];
  static const List<Color> gradientRed = [Color(0xFFF87171), Color(0xFFB91C1C)];
}

/// One very subtle shadow for resting cards (flat look, no glow).
class AppShadows {
  const AppShadows._();

  static List<BoxShadow> get card => [
    BoxShadow(
      color: AppColors.plum.withValues(alpha: 0.04),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
}
