import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/low_stock_card.dart';
import 'package:pos/modules/salon/features/products/presentation/products_providers.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_providers.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/orders_chart_section.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/period_selector.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/ranked_section.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/summary_cards.dart';

/// Salon dashboard tab: header + period chip, coloured cards, two bar charts,
/// top lists and payment types. Each section loads on its own.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final access = ref.watch(dashboardAccessProvider);
    final locale = Localizations.localeOf(context).toString();
    final today = DateFormat.MMMMEEEEd(locale).format(DateTime.now());

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navDashboard, subtitle: today),
      body: access.any
          ? _Sections(access: access)
          : EmptyView(
              icon: Icons.lock_outline_rounded,
              title: t.dashNoAccessTitle,
              message: t.dashNoAccessMessage,
            ),
    );
  }
}

class _Sections extends ConsumerWidget {
  const _Sections({required this.access});

  final DashboardAccess access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AppSpacing.lg);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dashboardSummaryProvider);
        ref.invalidate(serviceOrdersProvider);
        ref.invalidate(productOrdersProvider);
        ref.invalidate(topServicesProvider);
        ref.invalidate(topProductsProvider);
        ref.invalidate(paymentTypesProvider);
        ref.invalidate(productStatsProvider);
        await ref
            .read(dashboardSummaryProvider.future)
            .then((_) {})
            .catchError((_) {});
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.dashSummary, style: AppTextStyles.section),
              ),
              PeriodSelector(provider: dashboardPeriodProvider),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SummaryCards(access: access),
          if (access.products) const LowStockCard(),
          if (access.appointments) ...[
            gap,
            OrdersChartSection(
              title: t.dashOrdersChart,
              data: serviceOrdersProvider,
              period: serviceChartPeriodProvider,
              color: AppColors.rose,
              totalText: t.dashTotalBookings,
            ),
          ],
          if (access.products) ...[
            gap,
            OrdersChartSection(
              title: t.dashProductOrdersChart,
              data: productOrdersProvider,
              period: productChartPeriodProvider,
              color: AppColors.gradientBlue.last,
              totalText: t.dashTotalSales,
            ),
          ],
          if (access.appointments) ...[
            gap,
            RankedSection<RankedItem>(
              title: t.dashTopServices,
              data: topServicesProvider,
              toRow: (r) => (r.name, r.count),
              color: AppColors.gradientOrange.last,
              period: breakdownPeriodProvider,
            ),
          ],
          if (access.products) ...[
            gap,
            RankedSection<RankedItem>(
              title: t.dashTopProducts,
              data: topProductsProvider,
              toRow: (r) => (r.name, r.count),
              color: AppColors.gradientBlue.last,
              period: breakdownPeriodProvider,
            ),
          ],
          if (access.money) ...[
            gap,
            RankedSection<PaymentSlice>(
              title: t.dashPaymentTypes,
              data: paymentTypesProvider,
              toRow: (r) => (_typeName(r.type), r.amount),
              color: AppColors.gradientGreen.last,
              period: breakdownPeriodProvider,
              format: Money.format,
            ),
          ],
        ],
      ),
    );
  }

  /// "bank_transfer" -> "Bank transfer" (backend sends free-text keys).
  static String _typeName(String raw) {
    final s = raw.replaceAll('_', ' ').trim();
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }
}
