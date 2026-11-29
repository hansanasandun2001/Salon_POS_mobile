import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/dashboard/period_chip.dart';
import 'package:pos/core/widgets/dashboard/period_picker_sheet.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_providers.dart';

String dashboardPeriodLabel(AppLocalizations t, DashboardPeriod p) =>
    switch (p) {
      DashboardPeriod.today => t.dashToday,
      DashboardPeriod.thisWeek => t.dashThisWeek,
      DashboardPeriod.thisMonth => t.dashThisMonth,
      DashboardPeriod.thisYear => t.dashThisYear,
      DashboardPeriod.last7Days => t.dashLast7Days,
      DashboardPeriod.last30Days => t.dashLast30Days,
    };

/// "Today ▾" chip that writes the choice into [provider].
class PeriodSelector extends ConsumerWidget {
  const PeriodSelector({
    super.key,
    required this.provider,
    this.options = const [
      DashboardPeriod.today,
      DashboardPeriod.thisWeek,
      DashboardPeriod.thisMonth,
      DashboardPeriod.thisYear,
    ],
  });

  final NotifierProvider<DashboardPeriodNotifier, DashboardPeriod> provider;
  final List<DashboardPeriod> options;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final current = ref.watch(provider);
    return PeriodChip(
      label: dashboardPeriodLabel(t, current),
      onTap: () async {
        final picked = await PeriodPickerSheet.show<DashboardPeriod>(
          context,
          title: t.dashChoosePeriod,
          options: [for (final o in options) (o, dashboardPeriodLabel(t, o))],
          selected: current,
        );
        if (picked != null) ref.read(provider.notifier).select(picked);
      },
    );
  }
}
