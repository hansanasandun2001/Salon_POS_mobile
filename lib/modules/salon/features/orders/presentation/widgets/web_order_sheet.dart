import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';
import 'package:pos/modules/salon/features/orders/presentation/widgets/web_order_card.dart';

/// What the user picked in the details sheet.
enum WebOrderAction { ready, checkout, cancel, print }

/// "Order #N" details: customer, items, notes, total + the status actions.
Future<WebOrderAction?> showWebOrderSheet(
  BuildContext context,
  WebOrder o, {
  required bool canAct,
}) => showModalBottomSheet<WebOrderAction>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (ctx) => _Sheet(order: o, canAct: canAct),
);

class _Sheet extends StatelessWidget {
  const _Sheet({required this.order, required this.canAct});
  final WebOrder order;
  final bool canAct;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final o = order;
    final (label, kind) = webOrderStatusUi(t, o.status);
    void pick(WebOrderAction a) => Navigator.pop(context, a);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.orderTitle(o.number),
                    style: AppTextStyles.title,
                  ),
                ),
                StatusChip(label: label, kind: kind),
              ],
            ),
            DisplayRow(label: t.orderCustomer, value: o.customerName),
            if (o.customerPhone.isNotEmpty)
              DisplayRow(label: t.commonPhone, value: o.customerPhone),
            if ((o.customerEmail ?? '').isNotEmpty)
              DisplayRow(label: t.commonEmail, value: o.customerEmail!),
            if (o.createdAt.isNotEmpty)
              DisplayRow(label: t.commonDate, value: o.createdAt),
            const Divider(),
            for (final i in o.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${i.name} × ${i.quantity}',
                        style: AppTextStyles.body,
                      ),
                    ),
                    Text(Money.format(i.lineTotal)),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Text(t.orderTotalAmount, style: AppTextStyles.section),
                ),
                Text(
                  Money.format(o.total),
                  style: AppTextStyles.section.copyWith(color: AppColors.rose),
                ),
              ],
            ),
            if (o.notes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              DisplayRow(label: t.commonNotes, value: o.notes),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (canAct && o.canMarkReady) ...[
              OutlinedButton.icon(
                onPressed: () => pick(WebOrderAction.ready),
                icon: const Icon(Icons.inventory_rounded),
                label: Text(t.orderMarkReadyFull),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (canAct && o.canCheckout) ...[
              FilledButton.icon(
                onPressed: () => pick(WebOrderAction.checkout),
                icon: const Icon(Icons.point_of_sale_rounded),
                label: Text(t.orderProceedCheckout),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (o.canPrint) ...[
              OutlinedButton.icon(
                onPressed: () => pick(WebOrderAction.print),
                icon: const Icon(Icons.print_outlined),
                label: Text(t.orderPrintShare),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (canAct && o.canCancel)
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () => pick(WebOrderAction.cancel),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(t.orderCancel),
              ),
          ],
        ),
      ),
    );
  }
}
