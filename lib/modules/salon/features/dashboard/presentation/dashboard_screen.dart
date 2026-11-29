import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/l10n/app_localizations.dart';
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
    final session = ref.watch(sessionProvider).value;
    final access = ref.watch(dashboardAccessProvider);
    final locale = Localizations.localeOf(context).toString();
    final today = DateFormat.MMMMEEEEd(locale).format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session?.businessName.isNotEmpty == true
                  ? session!.businessName
                  : t.navDashboard,
              style: AppTextStyles.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              today,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ),
        actions: access.any
            ? [
                PeriodSelector(provider: dashboardPeriodProvider),
                const SizedBox(width: AppSpacing.screenPadding),
              ]
            : null,
      ),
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
        await ref
            .read(dashboardSummaryProvider.future)
            .then((_) {})
            .catchError((_) {});
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          SummaryCards(access: access),
          if (access.appointments) ...[
            gap,
            OrdersChartSection(
              title: t.dashOrdersChart,
              data: serviceOrdersProvider,
              period: serviceChartPeriodProvider,
              color: AppColors.gradientOrange.last,
            ),
          ],
          if (access.products) ...[
            gap,
            OrdersChartSection(
              title: t.dashProductOrdersChart,
              data: productOrdersProvider,
              period: productChartPeriodProvider,
              color: AppColors.gradientBlue.last,
            ),
          ],
          if (access.appointments) ...[
            gap,
            RankedSection<RankedItem>(
              title: t.dashTopServices,
              data: topServicesProvider,
              toRow: (r) => (r.name, r.count),
              color: AppColors.gradientOrange.last,
            ),
          ],
          if (access.products) ...[
            gap,
            RankedSection<RankedItem>(
              title: t.dashTopProducts,
              data: topProductsProvider,
              toRow: (r) => (r.name, r.count),
              color: AppColors.gradientBlue.last,
            ),
          ],
          if (access.money) ...[
            gap,
            RankedSection<PaymentSlice>(
              title: t.dashPaymentTypes,
              data: paymentTypesProvider,
              toRow: (r) => (_typeName(r.type), r.amount),
              color: AppColors.gradientGreen.last,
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
