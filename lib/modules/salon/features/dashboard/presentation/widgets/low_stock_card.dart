import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';
import 'package:pos/modules/salon/features/products/presentation/products_providers.dart';
import 'package:pos/modules/salon/salon_module.dart';

/// "Low stock" alert (server `products/stats`): only when some products are
/// low or out of stock. Tap → Products filtered to low stock.
class LowStockCard extends ConsumerWidget {
  const LowStockCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(planAllowsProvider(PlanFeature.products))) {
      return const SizedBox.shrink();
    }
    final stats = ref.watch(productStatsProvider).value;
    if (stats == null || stats.length < 4) return const SizedBox.shrink();
    final low = stats[2];
    final out = stats[3];
    if (low <= 0 && out <= 0) return const SizedBox.shrink();
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: AppCard(
        color: AppColors.warningBg,
        onTap: () => context.go('${SalonModule.productsPath}?stock=low'),
        child: Row(
          children: [
            Icon(Icons.inventory_2_outlined, color: AppColors.warning),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.dashLowStockTitle,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    t.dashLowStockBody(low, out),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.warning),
          ],
        ),
      ),
    );
  }
}
