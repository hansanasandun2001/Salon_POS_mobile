import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum AppButtonVariant { primary, secondary, text }

/// Button from docs/DESIGN.md §2. `onPressed == null` means disabled.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == AppButtonVariant.primary;
    final height = isPrimary
        ? AppSizes.primaryButtonHeight
        : AppSizes.secondaryButtonHeight;

    final Color bg;
    final Color fg;
    switch (variant) {
      case AppButtonVariant.primary:
        bg = AppColors.rose;
        fg = AppColors.surface;
      case AppButtonVariant.secondary:
        bg = AppColors.petal;
        fg = AppColors.plum;
      case AppButtonVariant.text:
        bg = Colors.transparent;
        fg = AppColors.rose;
    }

    // While loading we keep the normal colors but ignore taps.
    final disabled = onPressed == null && !isLoading;

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
      textStyle: WidgetStatePropertyAll(
        AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
      ),
      backgroundColor: WidgetStatePropertyAll(
        disabled
            ? (variant == AppButtonVariant.text
                  ? Colors.transparent
                  : AppColors.disabledBg)
            : bg,
      ),
      foregroundColor: WidgetStatePropertyAll(
        disabled ? AppColors.disabledText : fg,
      ),
    );

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconInRow),
                const SizedBox(width: AppSpacing.sm),
              ],
              // Flexible + center: Sinhala/Tamil labels may wrap to 2 lines.
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    // Primary: rose gradient + glow. The gradient sits behind a transparent
    // TextButton so ripple and shape stay normal.
    final raised = isPrimary && !disabled;
    final button = TextButton(
      onPressed: disabled
          ? null
          : (isLoading
                ? () {}
                : () {
                    HapticFeedback.lightImpact();
                    onPressed!();
                  }),
      style: raised
          ? style.copyWith(
              backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            )
          : style,
      child: child,
    );
    return SizedBox(
      width: variant == AppButtonVariant.text ? null : double.infinity,
      child: raised
          ? DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.button),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.gradientRose,
                ),
                boxShadow: AppShadows.button,
              ),
              child: button,
            )
          : button,
    );
  }
}
