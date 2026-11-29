import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/widgets/dashboard/bar_chart_view.dart';
import 'package:pos/core/widgets/dashboard/chart_card.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_providers.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/period_selector.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/section_async.dart';

/// Bar chart card with its own period chip (this week / this month).
class OrdersChartSection extends ConsumerWidget {
  const OrdersChartSection({
    super.key,
    required this.title,
    required this.data,
    required this.period,
    required this.color,
    required this.totalText,
  });

  final String title;
  final FutureProvider<List<OrdersPoint>> data;
  final NotifierProvider<DashboardPeriodNotifier, DashboardPeriod> period;
  final Color color;

  /// "Total: 12 bookings" from the sum of the chart (text from ARB).
  final String Function(int total) totalText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat.Md(locale);
    String label(String raw) {
      final d = DateTime.tryParse(raw);
      return d == null ? raw : fmt.format(d);
    }

    final points = ref.watch(data).value;
    return ChartCard(
      title: title,
      subtitle: points == null
          ? null
          : totalText(points.fold<int>(0, (sum, p) => sum + p.orders)),
      trailing: PeriodSelector(
        provider: period,
        options: const [DashboardPeriod.last7Days, DashboardPeriod.last30Days],
      ),
      child: SectionAsync<List<OrdersPoint>>(
        value: ref.watch(data),
        onRetry: () => ref.invalidate(data),
        isEmpty: (list) => list.every((p) => p.orders == 0),
        builder: (list) => BarChartView(
          labels: [for (final p in list) label(p.date)],
          values: [for (final p in list) p.orders.toDouble()],
          color: color,
        ),
      ),
    );
  }
}
