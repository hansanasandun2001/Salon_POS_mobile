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

/// Row of [StatBox]es that scrolls sideways on small phones.
/// Pass `null` for [boxes] while loading (shows grey placeholders).
class StatStrip extends StatelessWidget {
  const StatStrip({super.key, required this.boxes});

  final List<StatBox>? boxes;

  @override
  Widget build(BuildContext context) {
    final b = boxes;
    if (b == null || b.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: b.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) => ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 112),
          child: AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b[i].value, style: AppTextStyles.section),
                Text(
                  b[i].label,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
