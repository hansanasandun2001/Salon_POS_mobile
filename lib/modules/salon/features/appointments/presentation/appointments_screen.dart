import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/filter_chips.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_card.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_detail_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_form_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_status_ui.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/appointments/presentation/widgets/appointment_calendar.dart';
import 'package:pos/modules/salon/features/appointments/presentation/widgets/appointment_extra_filters.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Appointments tab: List (search, staff, status, day, paged cards with a
/// tint per date group) or Calendar (month grid). [initialQuery] /
/// [viewId] come from global search (`appointments?q=..&viewId=..`).
class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key, this.initialQuery = '', this.viewId});

  final String initialQuery;
  final String? viewId;

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  bool _calendar = false;
  bool _viewOpened = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isNotEmpty) {
      Future.microtask(
        () => ref
            .read(appointmentFiltersProvider.notifier)
            .setSearch(widget.initialQuery),
      );
    }
  }

  void _openDeepLinkedView(List<Appointment> items) {
    final id = widget.viewId;
    if (_viewOpened || id == null) return;
    final a = items.where((x) => x.id == id).firstOrNull;
    if (a == null) return;
    _viewOpened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final changed = await pushPage<bool>(
        context,
        AppointmentDetailPage(appointment: a),
      );
      if (changed == true) ref.read(appointmentsProvider.notifier).refresh();
    });
  }

  Future<void> _pickDay(AppointmentFilters filters) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(filters.date ?? '') ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (d != null) {
      ref
          .read(appointmentFiltersProvider.notifier)
          .setDate(DateFormat('yyyy-MM-dd').format(d));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(appointmentsProvider);
    final notifier = ref.read(appointmentsProvider.notifier);
    final stats = ref.watch(appointmentStatsProvider).value;
    final filters = ref.watch(appointmentFiltersProvider);
    final filtersNotifier = ref.read(appointmentFiltersProvider.notifier);
    final canCreate = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.appointmentsCreate);
    final items = list.value?.items ?? const <Appointment>[];
    _openDeepLinkedView(items);

    // Alternate background per date group (web list).
    final groupOf = <String, int>{};
    for (final a in items) {
      groupOf.putIfAbsent(a.date, () => groupOf.length);
    }

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.view_list_rounded),
              label: Text(t.calList),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.calendar_month_rounded),
              label: Text(t.calCalendar),
            ),
          ],
          selected: {_calendar},
          onSelectionChanged: (s) => setState(() => _calendar = s.first),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!_calendar) ...[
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
        ],
        Row(
          children: [
            Expanded(
              child: DebouncedSearch(
                hint: t.apptSearch,
                initialValue: widget.initialQuery,
                onChanged: filtersNotifier.setSearch,
              ),
            ),
            if (!_calendar) ...[
              const SizedBox(width: AppSpacing.sm),
              IconButton.outlined(
                tooltip: filters.date == null ? t.apptPickDay : t.apptAnyDay,
                icon: Icon(
                  filters.date == null
                      ? Icons.calendar_month_outlined
                      : Icons.event_busy_outlined,
                ),
                onPressed: filters.date == null
                    ? () => _pickDay(filters)
                    : () => filtersNotifier.setDate(null),
              ),
            ],
          ],
        ),
        if (!_calendar && filters.date != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(filters.date!),
          ),
        const SizedBox(height: AppSpacing.sm),
        const AppointmentExtraFilters(),
        const SizedBox(height: AppSpacing.sm),
        FilterChips(
          labels: [
            t.commonAll,
            for (final s in AppointmentStatus.all) appointmentStatusLabel(t, s),
          ],
          selected: filters.status,
          onChanged: filtersNotifier.setStatus,
        ),
      ],
    );

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navAppointments),
      floatingActionButton: canCreate
          ? OnlineOnlyFab(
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
      body: _calendar
          ? AppointmentCalendar(header: header)
          : PagedListView(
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
                child: header,
              ),
              itemBuilder: (context, a) => AppointmentCard(
                appointment: a,
                tinted: (groupOf[a.date] ?? 0).isOdd,
              ),
            ),
    );
  }
}
