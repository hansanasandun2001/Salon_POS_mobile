import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum BannerKind { success, info, warning, error }

/// Inline message box. Color + icon + text (never color alone).
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.message, required this.kind});

  final String message;
  final BannerKind kind;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon) = switch (kind) {
      BannerKind.success => (
        AppColors.success,
        AppColors.successBg,
        Icons.check_circle_rounded,
      ),
      BannerKind.info => (
        AppColors.info,
        AppColors.infoBg,
        Icons.cloud_off_rounded,
      ),
      BannerKind.warning => (
        AppColors.warning,
        AppColors.warningBg,
        Icons.info_rounded,
      ),
      BannerKind.error => (
        AppColors.error,
        AppColors.errorBg,
        Icons.error_rounded,
      ),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.iconInRow, color: fg),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
