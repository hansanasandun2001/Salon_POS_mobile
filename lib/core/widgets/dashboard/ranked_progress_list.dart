import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// One row of [RankedProgressList]. [fraction] is 0..1 (bar length).
class RankedProgressItem {
  const RankedProgressItem({
    required this.name,
    required this.valueText,
    required this.fraction,
  });

  final String name;
  final String valueText;
  final double fraction;
}

/// Rows of "name ... value" with a thin progress bar under each.
/// Names wrap to 2 lines so Sinhala / Tamil never overflow.
class RankedProgressList extends StatelessWidget {
  const RankedProgressList({
    super.key,
    required this.items,
    this.color = AppColors.rose,
  });

  final List<RankedProgressItem> items;
  final Color color;

  /// Builds items from (name, number) pairs; bars are relative to the biggest.
  static List<RankedProgressItem> fromCounts(
    List<(String, num)> rows, {
    String Function(num)? format,
  }) {
    final max = rows.fold<num>(0, (m, r) => r.$2 > m ? r.$2 : m);
    return [
      for (final r in rows)
        RankedProgressItem(
          name: r.$1,
          valueText: format != null ? format(r.$2) : '${r.$2}',
          fraction: max > 0 ? (r.$2 / max).toDouble() : 0,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  items[i].name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                items[i].valueText,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _Bar(fraction: items[i].fraction, color: color),
        ],
      ],
    );
  }
}

/// Thin bar: filled part = [fraction] of the track (0..1), nothing else.
class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: 6,
        color: AppColors.petal,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0,
          child: ColoredBox(color: color, child: const SizedBox(height: 6)),
        ),
      ),
    );
  }
}
