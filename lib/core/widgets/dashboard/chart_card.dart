import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../app_card.dart';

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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final heading = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.section),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                ],
              );
              if (trailing == null) return heading;
              // Title + chip in one row only when the title fits in about
              // half the width; else stack them (Tamil / big font), so a word
              // is never broken in the middle or cut with "…".
              final painter = TextPainter(
                text: TextSpan(text: title, style: AppTextStyles.section),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                maxLines: 1,
              )..layout();
              final fits = painter.width <= box.maxWidth * 0.55;
              painter.dispose();
              if (!fits) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: AppSpacing.sm),
                    trailing!,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: AppSpacing.sm),
                  trailing!,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}
