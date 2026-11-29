import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/core/widgets/segmented_tabs.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_providers.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/dashboard_body.dart';

/// Salon dashboard tab: period tabs + summary, chart and top lists.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final access = ref.watch(dashboardAccessProvider);
    final period = ref.watch(dashboardPeriodProvider);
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
      ),
      body: !access.any
          ? EmptyView(
              icon: Icons.lock_outline_rounded,
              title: t.dashNoAccessTitle,
              message: t.dashNoAccessMessage,
            )
          : _Content(period: period),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.period});

  final DashboardPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final data = ref.watch(dashboardDataProvider);
    final access = ref.watch(dashboardAccessProvider);

    final tabs = SegmentedTabs(
      labels: [t.dashToday, t.dashThisWeek, t.dashThisMonth],
      selectedIndex: DashboardPeriod.values.indexOf(period),
      onChanged: (i) => ref
          .read(dashboardPeriodProvider.notifier)
          .select(DashboardPeriod.values[i]),
    );

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dashboardDataProvider);
        await ref
            .read(dashboardDataProvider.future)
            .catchError(
              (_) => const DashboardData(summary: DashboardSummary()),
            );
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          tabs,
          const SizedBox(height: AppSpacing.lg),
          data.when(
            skipLoadingOnReload: false,
            loading: () =>
                const SizedBox(height: 360, child: LoadingView(itemCount: 4)),
            error: (e, _) => SizedBox(
              height: 360,
              child: ErrorView(
                message: _errorText(t, e),
                retryLabel: t.retry,
                onRetry: () => ref.invalidate(dashboardDataProvider),
              ),
            ),
            data: (d) => DashboardBody(data: d, access: access),
          ),
        ],
      ),
    );
  }

  static String _errorText(AppLocalizations t, Object e) {
    if (e is ApiException) {
      if (e.isOffline) return t.errorNetwork;
      if (e.type == ApiErrorType.forbidden) return t.noAccessMessage;
    }
    return t.errorGeneric;
  }
}
