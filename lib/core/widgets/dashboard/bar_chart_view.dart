import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Simple vertical bars. [labels] and [values] must have the same length.
/// Shows about 5 x-axis labels, so long ranges stay readable.
class BarChartView extends StatelessWidget {
  const BarChartView({
    super.key,
    required this.labels,
    required this.values,
    this.color = AppColors.rose,
    this.height = 180,
  });

  final List<String> labels;
  final List<double> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxY = values.fold<double>(1, (m, v) => v > m ? v : m);
    final step = (values.length / 5).ceil().clamp(1, 1000);
    // Own layer: scrolling the Dashboard moves the chart, never repaints it.
    return RepaintBoundary(
      child: SizedBox(
        height: height,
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
                    if (i < 0 || i >= labels.length || i % step != 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        labels[i],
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
              for (var i = 0; i < values.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: values[i],
                      color: color,
                      width: values.length > 14 ? 6 : 14,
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
    );
  }
}
