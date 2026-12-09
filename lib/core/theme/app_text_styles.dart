import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography tokens from docs/DESIGN.md §1. Minimum size is 12 sp.
/// Inter has no Sinhala/Tamil glyphs, so Noto fonts are the fallback.
/// Getters (not finals) so the text colour follows light / dark mode.
class AppTextStyles {
  const AppTextStyles._();

  static const String fontFamily = 'Inter';
  static const List<String> fontFallback = ['NotoSansSinhala', 'NotoSansTamil'];

  static TextStyle _style(double size, FontWeight weight, double lineHeight) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      color: AppColors.ink,
      // Same-width digits: money and counts do not jump when they change.
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle get display => _style(28, FontWeight.w700, 34);
  static TextStyle get title => _style(22, FontWeight.w700, 28);
  static TextStyle get section => _style(18, FontWeight.w600, 24);
  static TextStyle get body => _style(16, FontWeight.w400, 22);
  static TextStyle get bodySmall => _style(14, FontWeight.w400, 20);
  static TextStyle get label => _style(12, FontWeight.w500, 16);
}
