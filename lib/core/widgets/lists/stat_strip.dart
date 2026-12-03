import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_card.dart';

/// One small summary box: value on top, label below.
class StatBox {
  const StatBox(this.label, this.value);
  final String label;
  final String value;
}

/// Summary boxes that always fit the screen: up to 3 in one row, 4 as a
/// 2 x 2 grid (nothing is cut off or hidden behind a sideways scroll).
/// Pass `null` for [boxes] while loading.
class StatStrip extends StatelessWidget {
  const StatStrip({super.key, required this.boxes});

  final List<StatBox>? boxes;

  Widget _box(StatBox b) => AppCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.md,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(b.value, style: AppTextStyles.section),
        ),
        // One long word (Tamil "வாடிக்கையாளர்கள்") shrinks on one line instead
        // of breaking in the middle; several words wrap to 2 lines.
        if (b.label.trim().contains(' '))
          Text(
            b.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          )
        else
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              b.label,
              maxLines: 1,
              style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
            ),
          ),
      ],
    ),
  );

  Widget _row(List<StatBox> items) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(child: _box(items[i])),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final b = boxes;
    if (b == null || b.isEmpty) return const SizedBox.shrink();
    if (b.length <= 3) return _row(b);
    return Column(
      children: [
        for (var i = 0; i < b.length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _row(b.sublist(i, i + 2 > b.length ? b.length : i + 2)),
        ],
      ],
    );
  }
}
