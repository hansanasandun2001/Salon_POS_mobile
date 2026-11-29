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

  /// Brand gradients (subtle depth on nav, buttons, header).
  static const List<Color> gradientRose = [
    Color(0xFFE8337A),
    Color(0xFFC40F52),
  ];
  static const List<Color> gradientPlum = [
    Color(0xFF7A1655),
    Color(0xFF59083C),
  ];
  static const List<Color> gradientHeader = [
    Color(0xFFFFFFFF),
    Color(0xFFFDF0F7),
  ];
}

/// Soft, plum-tinted shadows used for the "floating" 3D look.
class AppShadows {
  const AppShadows._();

  static const Color _tint = Color(0xFF59083C);

  /// Resting cards.
  static List<BoxShadow> get card => [
    BoxShadow(
      color: _tint.withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: _tint.withValues(alpha: 0.03),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  /// Header bar / floating nav (higher up).
  static List<BoxShadow> get raised => [
    BoxShadow(
      color: _tint.withValues(alpha: 0.16),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: _tint.withValues(alpha: 0.06),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  /// Glow under the primary (rose) button.
  static List<BoxShadow> get button => [
    BoxShadow(
      color: const Color(0xFFD9145A).withValues(alpha: 0.30),
      blurRadius: 14,
      offset: const Offset(0, 6),
    ),
  ];
}
