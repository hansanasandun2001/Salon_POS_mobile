import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';

/// Single-choice chips in one scrollable row (status / category filters).
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) {
          final on = i == selected;
          return ChoiceChip(
            label: Text(
              labels[i],
              style: AppTextStyles.label.copyWith(
                color: on ? Colors.white : AppColors.ink,
              ),
            ),
            selected: on,
            showCheckmark: false,
            selectedColor: AppColors.plum,
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border),
            onSelected: (_) => onChanged(i),
          );
        },
      ),
    );
  }
}
