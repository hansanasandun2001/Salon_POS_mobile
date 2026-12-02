import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';

/// Status chip colours: pending amber, ready blue, completed green,
/// cancelled red (web).
(String, StatusKind) webOrderStatusUi(AppLocalizations t, WebOrderStatus s) =>
    switch (s) {
      WebOrderStatus.pending => (t.orderPending, StatusKind.warning),
      WebOrderStatus.ready => (t.orderReady, StatusKind.info),
      WebOrderStatus.completed => (t.orderCompleted, StatusKind.success),
      WebOrderStatus.cancelled => (t.orderCancelled, StatusKind.error),
    };

/// One web order: number, customer + phone, items, total, date, status and
/// the actions the status allows.
class WebOrderCard extends StatelessWidget {
  const WebOrderCard({
    super.key,
    required this.order,
    required this.busy,
    required this.onView,
    this.onReady,
    this.onCheckout,
    this.onPrint,
  });

  final WebOrder order;
  final bool busy;
  final VoidCallback onView;
  final VoidCallback? onReady;
  final VoidCallback? onCheckout;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final o = order;
    final (label, kind) = webOrderStatusUi(t, o.status);
    final muted = AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted);
    return AppCard(
      onTap: onView,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('#${o.number}', style: AppTextStyles.section),
              ),
              StatusChip(label: label, kind: kind),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(o.customerName, style: AppTextStyles.body),
          if (o.customerPhone.isNotEmpty) Text(o.customerPhone, style: muted),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    t.orderItemsCount(o.itemsCount),
                    o.createdAt,
                  ].where((e) => e.isNotEmpty).join(' · '),
                  style: muted,
                ),
              ),
              Text(
                Money.format(o.total),
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.rose,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (onReady != null && o.canMarkReady)
                OutlinedButton.icon(
                  onPressed: busy ? null : onReady,
                  icon: const Icon(Icons.inventory_rounded, size: 18),
                  label: Text(t.orderMarkReady),
                ),
              if (onCheckout != null && o.canCheckout)
                FilledButton.icon(
                  onPressed: busy ? null : onCheckout,
                  icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                  label: Text(t.apptCheckout),
                ),
              if (onPrint != null && o.canPrint)
                OutlinedButton.icon(
                  onPressed: busy ? null : onPrint,
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: Text(t.orderPrintBill),
                ),
              TextButton.icon(
                onPressed: onView,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: Text(t.commonView),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
