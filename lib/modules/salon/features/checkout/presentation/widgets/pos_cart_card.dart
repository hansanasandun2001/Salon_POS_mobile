import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_section_card.dart';

/// The cart: one row per line with − / quantity / + and the line total.
class PosCartCard extends StatelessWidget {
  const PosCartCard({
    super.key,
    required this.lines,
    required this.enabled,
    required this.onQuantity,
  });

  final List<CartLine> lines;
  final bool enabled;

  /// (line index, new quantity). 0 removes the line.
  final void Function(int index, int quantity) onQuantity;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final count = lines.fold<int>(0, (a, l) => a + l.quantity);
    return PosSectionCard(
      title: count > 0 ? '${t.coCart} ($count)' : t.coCart,
      icon: Icons.shopping_cart_outlined,
      child: lines.isEmpty
          ? Text(
              t.coCartEmpty,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < lines.length; i++) _row(context, i),
              ],
            ),
    );
  }

  Widget _row(BuildContext context, int i) {
    final t = AppLocalizations.of(context);
    final l = lines[i];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.name, style: AppTextStyles.bodySmall),
                Text(
                  '${Money.format(l.unitPrice)} · ${Money.format(l.total)}',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          // Full 48 dp tap targets (accessibility).
          IconButton(
            tooltip: l.quantity == 1 ? t.coQtyRemove : t.coQtyLess,
            icon: Icon(
              l.quantity == 1
                  ? Icons.delete_outline_rounded
                  : Icons.remove_circle_outline,
            ),
            onPressed: enabled ? () => onQuantity(i, l.quantity - 1) : null,
          ),
          Text('${l.quantity}', style: AppTextStyles.body),
          IconButton(
            tooltip: t.coQtyMore,
            icon: const Icon(Icons.add_circle_outline),
            onPressed: enabled ? () => onQuantity(i, l.quantity + 1) : null,
          ),
        ],
      ),
    );
  }
}
