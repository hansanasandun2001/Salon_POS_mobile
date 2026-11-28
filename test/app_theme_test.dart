import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/theme/app_theme.dart';

void main() {
  test('theme uses design tokens', () {
    final theme = AppTheme.light();
    expect(theme.colorScheme.primary, AppColors.rose);
    expect(theme.scaffoldBackgroundColor, AppColors.paper);
  });

  test('text styles match DESIGN.md and none is below 12 sp', () {
    expect(AppTextStyles.display.fontSize, 28);
    expect(AppTextStyles.body.fontSize, 16);
    expect(AppTextStyles.label.fontSize, 12);
    final all = [
      AppTextStyles.display,
      AppTextStyles.title,
      AppTextStyles.section,
      AppTextStyles.body,
      AppTextStyles.bodySmall,
      AppTextStyles.label,
    ];
    for (final s in all) {
      expect(s.fontSize, greaterThanOrEqualTo(12));
    }
  });

  test('size tokens', () {
    expect(AppSizes.primaryButtonHeight, 52);
    expect(AppSizes.touchTarget, 48);
    expect(AppRadius.button, 14);
  });
}
