import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Sticky bar at the bottom of the POS: Grand Total + Complete Checkout.
class PosBottomBar extends StatelessWidget {
  const PosBottomBar({
    super.key,
    required this.grandTotal,
    required this.submitting,
    required this.onComplete,
  });

  final num grandTotal;
  final bool submitting;

  /// `null` = cannot complete yet (empty cart or not fully paid).
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.coGrandTotal,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        Money.format(grandTotal),
                        style: AppTextStyles.section.copyWith(
                          color: AppColors.rose,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: AppButton(
                  label: t.coComplete,
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: submitting,
                  onPressed: submitting ? null : onComplete,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
