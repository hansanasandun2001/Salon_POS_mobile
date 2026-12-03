import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';

/// List row: title, optional subtitle, optional trailing, optional chevron.
class ListRowCard extends StatelessWidget {
  const ListRowCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSizes.listRowMinHeight - 2 * AppSpacing.md,
        ),
        child: LayoutBuilder(builder: (context, box) => _row(box.maxWidth)),
      ),
    );
  }

  Widget _row(double width) => Row(
    children: [
      if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.md)],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppTextStyles.body),
            if (subtitle != null)
              Text(
                subtitle!,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
          ],
        ),
      ),
      if (trailing != null) ...[
        const SizedBox(width: AppSpacing.sm),
        // At most 40% of the row, shrunk to fit: a long status chip
        // (Tamil, font 1.3) must never squeeze the title into pieces.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width * 0.4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: trailing,
          ),
        ),
      ],
      if (showChevron && onTap != null) ...[
        const SizedBox(width: AppSpacing.xs),
        Icon(
          Icons.chevron_right_rounded,
          size: AppSizes.icon,
          color: AppColors.inkMuted,
        ),
      ],
    ],
  );
}
