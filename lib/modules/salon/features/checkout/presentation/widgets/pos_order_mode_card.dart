import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';

/// Top card of the POS while a web order is loaded: "Web Order Pickup ·
/// #N · customer · N items loaded into cart" + "Switch to Walk-in Sale".
class PosOrderModeCard extends StatelessWidget {
  const PosOrderModeCard({
    super.key,
    required this.order,
    required this.enabled,
    required this.onWalkIn,
  });

  final WebOrder order;
  final bool enabled;
  final VoidCallback onWalkIn;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final o = order;
    final count = o.items.fold<int>(0, (a, i) => a + i.quantity);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.infoBg,
                foregroundColor: AppColors.info,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.orderPickupTitle, style: AppTextStyles.body),
                    Text(
                      [
                        '#${o.number}',
                        o.customerName,
                      ].where((e) => e.trim().isNotEmpty).join(' · '),
                      style: AppTextStyles.bodySmall,
                    ),
                    Text(
                      t.orderItemsLoaded(count),
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: enabled ? onWalkIn : null,
            icon: const Icon(Icons.person_outline_rounded, size: 18),
            label: Text(t.orderSwitchWalkIn),
          ),
        ],
      ),
    );
  }
}
