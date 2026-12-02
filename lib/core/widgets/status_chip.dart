import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum StatusKind { success, warning, error, info, neutral }

/// Small pill: always color + text (never color alone).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.kind});

  final String label;
  final StatusKind kind;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (kind) {
      StatusKind.success => (AppColors.success, AppColors.successBg),
      StatusKind.warning => (AppColors.warning, AppColors.warningBg),
      StatusKind.error => (AppColors.error, AppColors.errorBg),
      StatusKind.info => (AppColors.info, AppColors.infoBg),
      StatusKind.neutral => (AppColors.onPetal, AppColors.petal),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: AppTextStyles.label.copyWith(color: fg)),
    );
  }
}
