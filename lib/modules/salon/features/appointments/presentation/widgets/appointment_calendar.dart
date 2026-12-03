import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/day.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_card.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';

/// The 42 days (6 weeks, Sunday first) shown for [month]. Pure, unit tested.
List<DateTime> calendarDays(DateTime month) {
  final first = DateTime(month.year, month.month);
  final start = first.subtract(Duration(days: first.weekday % 7));
  return [
    for (var i = 0; i < 42; i++)
      DateTime(start.year, start.month, start.day + i),
  ];
}

/// Month calendar of the web (appointment-calendar): prev / next / Today,
/// month total, a count on every day; tapping a day lists its bookings
/// (sorted by time) as the normal cards. Uses the same filters as the list.
class AppointmentCalendar extends ConsumerStatefulWidget {
  const AppointmentCalendar({super.key, this.header});

  /// Filters shown above the month (scrolls with it).
  final Widget? header;

  @override
  ConsumerState<AppointmentCalendar> createState() =>
      _AppointmentCalendarState();
}

class _AppointmentCalendarState extends ConsumerState<AppointmentCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  String _day = Day.today();

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final async = ref.watch(monthAppointmentsProvider(_month));
    final all = async.value ?? const <Appointment>[];
    final byDay = <String, List<Appointment>>{};
    for (final a in all) {
      (byDay[a.date] ??= []).add(a);
    }
    final dayList = [...?byDay[_day]]
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(monthAppointmentsProvider(_month)),
      child: ListView(
        // Bottom: room for the "Add" button over the last card.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.screenPadding,
          AppSpacing.screenPadding,
          AppSizes.fabClearance,
        ),
        children: [
          if (widget.header != null) ...[
            widget.header!,
            const SizedBox(height: AppSpacing.md),
          ],
          Row(
            children: [
              IconButton(
                tooltip: t.calPrevMonth,
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      DateFormat.yMMMM(locale).format(_month),
                      style: AppTextStyles.section,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      t.calMonthTotal(all.length),
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: t.calNextMonth,
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Align(
            child: TextButton(
              onPressed: () => setState(() {
                final n = DateTime.now();
                _month = DateTime(n.year, n.month);
                _day = Day.today();
              }),
              child: Text(t.calToday),
            ),
          ),
          if (async.isLoading) const LinearProgressIndicator(),
          if (async.hasError)
            ErrorView(
              message: errorText(context, async.error!),
              retryLabel: t.retry,
              onRetry: () => ref.invalidate(monthAppointmentsProvider(_month)),
            ),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: _grid(locale, byDay),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            DateFormat.yMMMMEEEEd(locale).format(DateTime.parse(_day)),
            style: AppTextStyles.section,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (dayList.isEmpty && async.hasValue)
            Text(
              t.calNoAppointments,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          for (final a in dayList)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppointmentCard(appointment: a),
            ),
        ],
      ),
    );
  }

  Widget _grid(String locale, Map<String, List<Appointment>> byDay) {
    final days = calendarDays(_month);
    final names = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(days[i]).characters.take(2).toString(),
    ];
    final today = Day.today();
    return Column(
      children: [
        Row(
          children: [
            for (final n in names)
              Expanded(
                child: Text(
                  n,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
          ],
        ),
        for (var w = 0; w < 6; w++)
          Row(
            children: [
              for (final d in days.skip(w * 7).take(7))
                Expanded(
                  child: _cell(d, byDay[Day.ymd(d)]?.length ?? 0, today),
                ),
            ],
          ),
      ],
    );
  }

  Widget _cell(DateTime d, int count, String today) {
    final key = Day.ymd(d);
    final inMonth = d.month == _month.month;
    final selected = key == _day;
    final isToday = key == today;
    final t = AppLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '${d.day}, ${t.calCount(count)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.field),
        onTap: () => setState(() {
          _day = key;
          if (!inMonth) _month = DateTime(d.year, d.month);
        }),
        child: Container(
          margin: const EdgeInsets.all(2),
          constraints: const BoxConstraints(minHeight: 44),
          decoration: BoxDecoration(
            color: selected ? AppColors.rose : null,
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: isToday && !selected
                ? Border.all(color: AppColors.rose)
                : null,
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${d.day}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: selected
                        ? AppColors.onBrand
                        : inMonth
                        ? AppColors.ink
                        : AppColors.disabledText,
                  ),
                ),
                if (count > 0)
                  Text(
                    '$count',
                    style: AppTextStyles.label.copyWith(
                      color: selected ? AppColors.onBrand : AppColors.rose,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
