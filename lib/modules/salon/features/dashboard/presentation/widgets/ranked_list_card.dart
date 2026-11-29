import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_card.dart';

/// A titled list of "name .... value" rows (top services, payment types...).
/// Names wrap to 2 lines so Sinhala / Tamil text never overflows.
class RankedListCard extends StatelessWidget {
  const RankedListCard({super.key, required this.title, required this.rows});

  final String title;

  /// (name, already formatted value)
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(height: AppSpacing.xl, color: AppColors.border),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  rows[i].$2,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.rose,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
