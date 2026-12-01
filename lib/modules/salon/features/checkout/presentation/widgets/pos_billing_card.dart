import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_section_card.dart';

/// "Billing Breakdown": subtotal, discount in LKR with 5 / 10 / 15 % quick
/// buttons (they fill an amount, web rule), grand total.
class PosBillingCard extends StatelessWidget {
  const PosBillingCard({
    super.key,
    required this.totals,
    required this.discount,
    required this.canDiscount,
    required this.enabled,
    required this.onChanged,
  });

  final CartTotals totals;
  final TextEditingController discount;

  /// Permission `applyDiscounts`.
  final bool canDiscount;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PosSectionCard(
      title: t.coBillingBreakdown,
      icon: Icons.receipt_long_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PosTotalRow(label: t.coSubtotal, value: totals.subtotal),
          if (canDiscount) ...[
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: t.coDiscount,
              controller: discount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: enabled,
              errorText: totals.discountOk ? null : t.coDiscountTooBig,
              onChanged: (_) => onChanged(),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final pct in const [5, 10, 15])
                  ActionChip(
                    label: Text('$pct%'),
                    onPressed: !enabled || totals.subtotal <= 0
                        ? null
                        : () {
                            discount.text =
                                '${(totals.subtotal * pct / 100).round()}';
                            onChanged();
                          },
                  ),
              ],
            ),
          ],
          if (totals.discount > 0)
            PosTotalRow(
              label: t.coDiscount.replaceAll(' (Rs.)', ''),
              value: -totals.discount,
            ),
          const Divider(height: AppSpacing.xl),
          PosTotalRow(
            label: t.coGrandTotal,
            value: totals.grandTotal,
            bold: true,
          ),
        ],
      ),
    );
  }
}

/// Label on the left, money on the right.
class PosTotalRow extends StatelessWidget {
  const PosTotalRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
  });

  final String label;
  final num value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = (bold ? AppTextStyles.section : AppTextStyles.body).copyWith(
      color: color ?? (bold ? AppColors.ink : null),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            value < 0 ? '-${Money.format(-value)}' : Money.format(value),
            style: style,
          ),
        ],
      ),
    );
  }
}
