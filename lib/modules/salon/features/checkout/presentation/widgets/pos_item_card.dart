import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';

/// One catalog item like the web POS card: name, SKU, "N in stock", price
/// and "+ Add". Out-of-stock products cannot be added.
class PosItemCard extends StatelessWidget {
  const PosItemCard({
    super.key,
    required this.line,
    required this.onAdd,
    this.inCart = 0,
  });

  final CartLine line;

  /// `null` = disabled (submitting).
  final VoidCallback? onAdd;

  /// Quantity already in the cart (shown as a small badge).
  final int inCart;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final stock = line.maxQuantity;
    final out = stock != null && stock <= 0;
    final meta = [
      if (line.sku.isNotEmpty) t.coSku(line.sku),
      if (stock != null) out ? t.coOutOfStock : t.productStockUnits('$stock'),
      if (!line.isProduct && line.category.isNotEmpty) line.category,
    ].join(' · ');
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: AppTextStyles.body),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    style: AppTextStyles.label.copyWith(
                      color: out ? AppColors.error : AppColors.inkMuted,
                    ),
                  ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  Money.format(line.unitPrice),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.rose,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Badge(
            isLabelVisible: inCart > 0,
            label: Text('$inCart'),
            // Capped width: Sinhala / Tamil labels wrap instead of overflowing.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(64, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                ),
                onPressed: out ? null : onAdd,
                child: Text(
                  t.coAddToCart,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
