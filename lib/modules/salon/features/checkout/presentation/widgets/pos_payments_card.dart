import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_billing_card.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_section_card.dart';

/// Web labels of the POS payment methods.
String posMethodLabel(AppLocalizations t, String m) => switch (m) {
  'card' => t.coMethodCard,
  'bank' => t.coMethodBank,
  'digital' => t.coMethodDigital,
  _ => t.coMethodCash,
};

/// "Payments": method + amount, Cash Full / Card Full, total paid and
/// balance due (or change to return). Full payment is required (web rule).
class PosPaymentsCard extends StatelessWidget {
  const PosPaymentsCard({
    super.key,
    required this.totals,
    required this.method,
    required this.paid,
    required this.enabled,
    required this.onMethod,
    required this.onChanged,
  });

  final CartTotals totals;
  final String method;
  final TextEditingController paid;
  final bool enabled;
  final ValueChanged<String> onMethod;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PosSectionCard(
      title: t.coPayments,
      icon: Icons.payments_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey(method),
            initialValue: method,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.coPaymentMethod),
            items: [
              for (final m in checkoutMethods)
                DropdownMenuItem(value: m, child: Text(posMethodLabel(t, m))),
            ],
            onChanged: enabled ? (v) => onMethod(v ?? method) : null,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: t.coPaidAmount,
            controller: paid,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            enabled: enabled,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final m in const ['cash', 'card'])
                ActionChip(
                  avatar: Icon(
                    m == 'cash'
                        ? Icons.payments_outlined
                        : Icons.credit_card_rounded,
                    size: 18,
                  ),
                  label: Text(m == 'cash' ? t.coCashFull : t.coCardFull),
                  onPressed: !enabled || totals.grandTotal <= 0
                      ? null
                      : () {
                          onMethod(m);
                          paid.text = _plain(totals.grandTotal);
                          onChanged();
                        },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          PosTotalRow(label: t.coTotalPaid, value: totals.paid),
          if (totals.subtotal > 0 && totals.balanceDue > 0)
            PosTotalRow(
              label: t.coBalance,
              value: totals.balanceDue,
              color: AppColors.error,
            ),
          if (totals.change > 0)
            PosTotalRow(
              label: t.coChange,
              value: totals.change,
              color: AppColors.success,
            ),
          if (totals.subtotal > 0 && totals.balanceDue > 0)
            Text(
              t.coFullRequired,
              style: AppTextStyles.label.copyWith(color: AppColors.error),
            ),
        ],
      ),
    );
  }

  /// 1500 not 1500.0 in the field.
  static String _plain(num v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2);
}
