import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/hero_amount_card.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/orders_chart_card.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/ranked_list_card.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/stat_tile.dart';

/// The loaded dashboard: hero revenue, stat tiles, chart and top lists.
/// Only the parts [access] allows are built.
class DashboardBody extends StatelessWidget {
  const DashboardBody({super.key, required this.data, required this.access});

  final DashboardData data;
  final DashboardAccess access;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = data.summary;

    final tiles = <Widget>[
      if (access.money)
        StatTile(
          icon: Icons.payments_outlined,
          value: Money.format(s.payments),
          label: t.dashPayments,
        ),
      if (access.appointments) ...[
        StatTile(
          icon: Icons.event_available_outlined,
          value: '${s.appointments}',
          label: t.dashAppointments,
        ),
        StatTile(
          icon: Icons.event_busy_outlined,
          value: '${s.cancelledAppointments}',
          label: t.dashCancelled,
        ),
        StatTile(
          icon: Icons.percent_rounded,
          value: '${s.appointmentRate}%',
          label: t.dashBookingRate,
        ),
      ],
      if (access.customers)
        StatTile(
          icon: Icons.people_outline_rounded,
          value: '${s.customers}',
          label: t.dashCustomers,
        ),
      if (access.products)
        StatTile(
          icon: Icons.shopping_bag_outlined,
          value: '${s.soldProducts}',
          label: t.dashSoldProducts,
        ),
    ];

    final showChart =
        access.appointments && data.serviceOrders.any((p) => p.orders > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (access.money)
          HeroAmountCard(
            label: t.dashRevenue,
            amount: Money.format(s.revenue),
            caption: t.dashRevenueCaption,
          ),
        if (tiles.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _TwoColumns(children: tiles),
        ],
        if (data.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: EmptyView(
              icon: Icons.insights_outlined,
              title: t.dashEmptyTitle,
              message: t.dashEmptyMessage,
            ),
          )
        else ...[
          if (showChart) ...[
            const SizedBox(height: AppSpacing.sectionGap),
            OrdersChartCard(
              title: t.dashOrdersChart,
              points: data.serviceOrders,
            ),
          ],
          if (data.topServices.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            RankedListCard(
              title: t.dashTopServices,
              rows: [for (final r in data.topServices) (r.name, '${r.count}')],
            ),
          ],
          if (data.topProducts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            RankedListCard(
              title: t.dashTopProducts,
              rows: [for (final r in data.topProducts) (r.name, '${r.count}')],
            ),
          ],
          if (data.paymentTypes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            RankedListCard(
              title: t.dashPaymentTypes,
              rows: [
                for (final r in data.paymentTypes)
                  (r.type, Money.format(r.amount)),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// Lays children in 2 columns; each row is as tall as its tallest card.
class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: AppSpacing.listGap),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < children.length) {
        rows.add(const SizedBox(height: AppSpacing.listGap));
      }
    }
    return Column(children: rows);
  }
}
