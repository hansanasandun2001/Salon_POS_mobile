import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/dashboard/gradient_stat_card.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_providers.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/section_async.dart';

/// 2-column grid of coloured cards. Only cards the user may see are built.
class SummaryCards extends ConsumerWidget {
  const SummaryCards({super.key, required this.access});

  final DashboardAccess access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final count = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    // Previous period (null while loading / if it failed -> no rings).
    final prev = ref.watch(previousSummaryProvider).value;
    int? ring(num now, num? before) =>
        before == null ? null : changeRing(now, before);

    return SectionAsync<DashboardSummary>(
      value: ref.watch(dashboardSummaryProvider),
      onRetry: () => ref.invalidate(dashboardSummaryProvider),
      loadingHeight: 200,
      builder: (s) {
        final vsPrevious = t.dashRingVsPrevious;
        final cards = <Widget>[
          if (access.money)
            GradientStatCard(
              gradient: AppColors.gradientBlue,
              icon: Icons.payments_outlined,
              label: t.dashRevenue,
              value: Money.format(s.revenue),
              totalCountText: t.dashTotalCount(count.format(s.payments)),
              ringPercent: ring(s.revenue, prev?.revenue),
              ringHint: vsPrevious,
            ),
          if (access.appointments)
            GradientStatCard(
              gradient: AppColors.gradientOrange,
              icon: Icons.event_available_outlined,
              label: t.dashAppointments,
              value: count.format(s.appointments),
              totalCountText: t.dashTotalCount(count.format(s.appointments)),
              // Real backend value.
              ringPercent: s.appointmentRate,
              ringHint: t.dashRingRate,
            ),
          if (access.customers)
            GradientStatCard(
              gradient: AppColors.gradientGreen,
              icon: Icons.people_outline_rounded,
              label: t.dashCustomers,
              value: count.format(s.customers),
              totalCountText: t.dashTotalCount(count.format(s.customers)),
              ringPercent: ring(s.customers, prev?.customers),
              ringHint: vsPrevious,
            ),
          if (access.products)
            GradientStatCard(
              gradient: AppColors.gradientRed,
              icon: Icons.shopping_bag_outlined,
              label: t.dashSoldProducts,
              value: count.format(s.soldProducts),
              totalCountText: t.dashTotalCount(count.format(s.soldProducts)),
              ringPercent: ring(s.soldProducts, prev?.soldProducts),
              ringHint: vsPrevious,
            ),
        ];
        return _TwoColumns(children: cards);
      },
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
      if (i > 0) rows.add(const SizedBox(height: AppSpacing.listGap));
      // A lonely last card spans the full width, so there is no empty hole.
      if (i + 1 >= children.length && children.length > 1) {
        rows.add(children[i]);
        continue;
      }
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
    }
    return Column(children: rows);
  }
}
