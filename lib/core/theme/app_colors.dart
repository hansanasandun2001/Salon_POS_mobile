import 'package:flutter/material.dart';

/// Color tokens from docs/DESIGN.md §1. Never use raw hex in screens.
///
/// Brand colours (plum, rose, dashboard gradients) are the same in light and
/// dark mode. The neutral and status colours switch with [useDark]; the app
/// root calls it when the theme mode changes and then rebuilds every widget
/// (see `ThemeModeScope`), so screens can keep using `AppColors.ink` etc.
class AppColors {
  const AppColors._();

  static bool _dark = false;

  /// True while the dark palette is active.
  static bool get isDark => _dark;

  /// Called only by the app root when the effective brightness changes.
  static void useDark(bool dark) => _dark = dark;

  static const Color plum = Color(0xFF59083C);
  static const Color rose = Color(0xFFD9145A);

  /// Text / icons drawn on [petal] (plum in light, light pink in dark).
  static Color get onPetal => _dark ? const Color(0xFFF9C6E0) : plum;

  static Color get petal =>
      _dark ? const Color(0xFF3A1430) : const Color(0xFFFCE7F3);
  static Color get paper =>
      _dark ? const Color(0xFF140B12) : const Color(0xFFFFFAFC);
  static Color get surface =>
      _dark ? const Color(0xFF21151E) : const Color(0xFFFFFFFF);
  static Color get ink =>
      _dark ? const Color(0xFFF5EAF1) : const Color(0xFF251827);
  static Color get inkMuted =>
      _dark ? const Color(0xFFC2B1BD) : const Color(0xFF6B5A6E);
  static Color get border =>
      _dark ? const Color(0xFF3B2B36) : const Color(0xFFEADCE4);

  static Color get disabledBg =>
      _dark ? const Color(0xFF33252F) : const Color(0xFFEADDE5);
  static Color get disabledText =>
      _dark ? const Color(0xFF9A8A95) : const Color(0xFF7A6A78);

  static Color get success =>
      _dark ? const Color(0xFF6FD3A6) : const Color(0xFF126649);
  static Color get successBg =>
      _dark ? const Color(0xFF0F2E22) : const Color(0xFFE7F4EE);
  static Color get warning =>
      _dark ? const Color(0xFFF5B851) : const Color(0xFF9A5B00);
  static Color get warningBg =>
      _dark ? const Color(0xFF3A2A0A) : const Color(0xFFFFF1D6);
  static Color get error =>
      _dark ? const Color(0xFFFF8A80) : const Color(0xFFB42318);
  static Color get errorBg =>
      _dark ? const Color(0xFF3D1512) : const Color(0xFFFEE4E2);

  /// Informational status, e.g. web order "Ready for Pickup" (blue).
  static Color get info =>
      _dark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8);
  static Color get infoBg =>
      _dark ? const Color(0xFF13233F) : const Color(0xFFDBEAFE);

  /// Always-white text / icons on brand colours (rose buttons, plum header).
  static const Color onBrand = Color(0xFFFFFFFF);

  /// Softer text on plum (secondary lines on the hero card).
  static const Color onBrandMuted = Color(0xFFFCE7F3);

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
      color: AppColors.plum.withValues(alpha: AppColors.isDark ? 0 : 0.04),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
}
