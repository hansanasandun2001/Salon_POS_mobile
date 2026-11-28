import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography tokens from docs/DESIGN.md §1. Minimum size is 12 sp.
/// Inter has no Sinhala/Tamil glyphs, so Noto fonts are the fallback.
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
    );
  }

  static final TextStyle display = _style(28, FontWeight.w700, 34);
  static final TextStyle title = _style(22, FontWeight.w700, 28);
  static final TextStyle section = _style(18, FontWeight.w600, 24);
  static final TextStyle body = _style(16, FontWeight.w400, 22);
  static final TextStyle bodySmall = _style(14, FontWeight.w400, 20);
  static final TextStyle label = _style(12, FontWeight.w500, 16);
}
