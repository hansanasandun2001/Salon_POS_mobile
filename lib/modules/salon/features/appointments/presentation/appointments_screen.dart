import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/filter_chips.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_detail_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_form_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_status_ui.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Appointments tab: search, status chips, day picker, paged list.
class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(appointmentsProvider);
    final notifier = ref.read(appointmentsProvider.notifier);
    final stats = ref.watch(appointmentStatsProvider).value;
    final filters = ref.watch(appointmentFiltersProvider);
    final filtersNotifier = ref.read(appointmentFiltersProvider.notifier);
    final canCreate = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.appointmentsCreate);

    Future<void> pickDay() async {
      final now = DateTime.now();
      final d = await showDatePicker(
        context: context,
        initialDate: DateTime.tryParse(filters.date ?? '') ?? now,
        firstDate: DateTime(now.year - 2),
        lastDate: DateTime(now.year + 2),
      );
      if (d != null) {
        filtersNotifier.setDate(DateFormat('yyyy-MM-dd').format(d));
      }
    }

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navAppointments),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () async {
                if (await pushPage<bool>(
                      context,
                      const AppointmentFormPage(),
                    ) ==
                    true) {
                  notifier.refresh();
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(t.commonAdd),
            )
          : null,
      body: PagedListView(
        value: list,
        onRefresh: () async {
          ref.invalidate(appointmentStatsProvider);
          await notifier.refresh();
        },
        onLoadMore: notifier.loadMore,
        emptyIcon: Icons.event_busy_outlined,
        emptyTitle: t.apptNone,
        emptyMessage: t.apptNoneMessage,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            children: [
              StatStrip(
                boxes: stats == null
                    ? null
                    : [
                        StatBox(t.apptStatToday, '${stats[0]}'),
                        StatBox(t.apptStatTotal, '${stats[1]}'),
                        StatBox(t.apptStatUpcoming, '${stats[2]}'),
                        StatBox(t.apptStatCancelled, '${stats[3]}'),
                      ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: DebouncedSearch(
                      hint: t.apptSearch,
                      onChanged: filtersNotifier.setSearch,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.outlined(
                    tooltip: filters.date == null
                        ? t.apptPickDay
                        : t.apptAnyDay,
                    icon: Icon(
                      filters.date == null
                          ? Icons.calendar_month_outlined
                          : Icons.event_busy_outlined,
                    ),
                    onPressed: filters.date == null
                        ? pickDay
                        : () => filtersNotifier.setDate(null),
                  ),
                ],
              ),
              if (filters.date != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(filters.date!),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              FilterChips(
                labels: [
                  t.commonAll,
                  for (final s in AppointmentStatus.all)
                    appointmentStatusLabel(t, s),
                ],
                selected: filters.status,
                onChanged: filtersNotifier.setStatus,
              ),
            ],
          ),
        ),
        itemBuilder: (context, a) => ListRowCard(
          title: a.customerName.isEmpty ? a.number : a.customerName,
          subtitle: [
            a.number,
            a.customerPhone,
            '${a.date} ${formatApiTime(a.startTime)}'.trim(),
            a.services.map((s) => s.name).join(', '),
            a.staffName,
          ].where((e) => e.isNotEmpty).join(' · '),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip(
                label: appointmentStatusLabel(t, a.status),
                kind: appointmentStatusKind(a.status),
              ),
              if (a.total > 0) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(Money.format(a.total), style: AppTextStyles.bodySmall),
              ],
            ],
          ),
          onTap: () async {
            if (await pushPage<bool>(
                  context,
                  AppointmentDetailPage(appointment: a),
                ) ==
                true) {
              notifier.refresh();
            }
          },
        ),
      ),
    );
  }
}
