import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Plum card with a big amount. [amount] is already formatted (see money.dart).
class HeroAmountCard extends StatelessWidget {
  const HeroAmountCard({
    super.key,
    required this.label,
    required this.amount,
    this.caption,
  });

  final String label;
  final String amount;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.plum,
        borderRadius: BorderRadius.circular(AppRadius.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.onBrandMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            amount,
            style: AppTextStyles.display.copyWith(color: AppColors.onBrand),
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              caption!,
              style: AppTextStyles.label.copyWith(
                color: AppColors.onBrandMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
