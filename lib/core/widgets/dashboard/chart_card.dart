import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../app_card.dart';
import 'title_chip_layout.dart';

/// Card with a title, an optional chip on the right (e.g. PeriodChip) and a body.
class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.subtitle,
  });

  final String title;
  final Widget? trailing;

  /// Small muted line under the title, e.g. "Total: 12 bookings".
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.section,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
          ),
      ],
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (trailing == null)
            heading
          else
            // Chip beside the title when the title fits next to it in at
            // most 2 lines; else under it. Same rule for en / si / ta.
            TitleChipLayout(
              title: title,
              titleStyle: AppTextStyles.section,
              gap: AppSpacing.sm,
              heading: heading,
              chip: trailing!,
            ),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}
