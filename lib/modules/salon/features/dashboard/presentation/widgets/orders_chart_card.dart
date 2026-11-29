import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';

/// Bar chart: number of service orders per day.
class OrdersChartCard extends StatelessWidget {
  const OrdersChartCard({super.key, required this.title, required this.points});

  final String title;
  final List<OrdersPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxY = points.fold<int>(1, (m, p) => p.orders > m ? p.orders : m);
    // Show about 5 date labels, not all of them.
    final step = (points.length / 5).ceil().clamp(1, 1000);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: maxY * 1.2,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= points.length || i % step != 0) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            _shortDate(points[i].date),
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].orders.toDouble(),
                          color: AppColors.rose,
                          width: points.length > 14 ? 6 : 14,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "2026-11-29" -> "11-29". Anything else is shown as it is.
  static String _shortDate(String d) {
    final m = RegExp(r'^\d{4}-(\d{2}-\d{2})').firstMatch(d);
    return m?.group(1) ?? d;
  }
}
