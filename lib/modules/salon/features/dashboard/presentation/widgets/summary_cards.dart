import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/dashboard/gradient_stat_card.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/domain/summary_change.dart';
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
    return SectionAsync<DashboardSummary>(
      value: ref.watch(dashboardSummaryProvider),
      onRetry: () => ref.invalidate(dashboardSummaryProvider),
      loadingHeight: 200,
      builder: (s) {
        // Changes load after the numbers; until then (or on failure) the
        // cards show without the % pill.
        final ch = ref.watch(summaryChangesProvider).value;
        final vs = dashboardChangeSubtitle(
          t,
          ref.watch(dashboardPeriodProvider),
        );
        GradientStatCard card({
          required List<Color> gradient,
          required IconData icon,
          required String label,
          required String value,
          required String total,
          required SummaryChange? change,
          String? caption,
        }) => GradientStatCard(
          gradient: gradient,
          icon: icon,
          label: label,
          value: value,
          totalCountText: t.dashTotalCount(total),
          caption: caption,
          changeText: change?.label(t.dashChangeNew),
          changeUp: change?.isUp ?? true,
          changeSubtitle: change == null ? null : vs,
          // Ring = min(|change|, 100): exact, never for "New".
          ringPercent: change?.ringPercent,
          ringIcon: (change?.isUp ?? true)
              ? Icons.trending_up_rounded
              : Icons.trending_down_rounded,
          ringHint: vs,
        );
        final cards = <Widget>[
          if (access.money)
            card(
              gradient: AppColors.gradientBlue,
              icon: Icons.payments_outlined,
              label: t.dashRevenue,
              value: Money.format(s.revenue),
              total: count.format(s.payments),
              change: ch?.revenue,
            ),
          if (access.appointments)
            card(
              gradient: AppColors.gradientOrange,
              icon: Icons.event_available_outlined,
              label: t.dashAppointments,
              value: count.format(s.appointments),
              total: count.format(s.appointments),
              change: ch?.appointments,
              // Real backend value, now as text (the ring shows the change).
              caption: t.dashAppointmentRateValue(s.appointmentRate),
            ),
          if (access.customers)
            card(
              gradient: AppColors.gradientGreen,
              icon: Icons.people_outline_rounded,
              label: t.dashCustomers,
              value: count.format(s.customers),
              total: count.format(s.customers),
              change: ch?.customers,
            ),
          if (access.products)
            card(
              gradient: AppColors.gradientRed,
              icon: Icons.shopping_bag_outlined,
              label: t.dashSoldProducts,
              value: count.format(s.soldProducts),
              total: count.format(s.soldProducts),
              change: ch?.soldProducts,
            ),
        ];
        return _TwoColumns(children: cards);
      },
    );
  }
}

/// "vs yesterday" / "vs last week" ... for the chosen header period.
String dashboardChangeSubtitle(AppLocalizations t, DashboardPeriod p) =>
    switch (p) {
      DashboardPeriod.today => t.dashVsYesterday,
      DashboardPeriod.thisWeek => t.dashVsLastWeek,
      DashboardPeriod.thisMonth => t.dashVsLastMonth,
      DashboardPeriod.thisYear => t.dashVsLastYear,
      DashboardPeriod.last7Days => t.dashVsPrev7Days,
      DashboardPeriod.last30Days => t.dashVsPrev30Days,
    };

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
