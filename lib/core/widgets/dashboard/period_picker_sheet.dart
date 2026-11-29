import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Bottom sheet to choose one option (period). Returns the chosen value,
/// or null when dismissed. Texts come from the caller (ARB).
class PeriodPickerSheet {
  const PeriodPickerSheet._();

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<(T, String)> options,
    required T selected,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            0,
            AppSpacing.screenPadding,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.section),
              const SizedBox(height: AppSpacing.sm),
              for (final o in options)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: AppSizes.touchTarget,
                  title: Text(o.$2, style: AppTextStyles.body),
                  trailing: o.$1 == selected
                      ? const Icon(Icons.check_rounded, color: AppColors.rose)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(o.$1),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
