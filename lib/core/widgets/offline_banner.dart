import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Thin bar shown on every screen while offline.
/// [pendingText] e.g. "3 bills waiting to sync" (optional).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.message, this.pendingText});

  final String message;
  final String? pendingText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.warningBg,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: AppSizes.iconInRow,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              pendingText == null ? message : '$message · $pendingText',
              style: AppTextStyles.label.copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}
