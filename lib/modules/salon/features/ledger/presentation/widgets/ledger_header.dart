import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/ledger/presentation/ledger_providers.dart';

/// Stat boxes + search + date-range button shown above every ledger list.
class LedgerHeader extends ConsumerWidget {
  const LedgerHeader({super.key, required this.stats});

  /// Stat boxes (null while loading / when the stats call failed).
  final List<StatBox>? stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final f = ref.watch(ledgerFiltersProvider);
    final notifier = ref.read(ledgerFiltersProvider.notifier);
    final iso = DateFormat('yyyy-MM-dd');
    final hasRange = f.from != null && f.to != null;

    Future<void> pick() async {
      final now = DateTime.now();
      final r = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 5),
        lastDate: DateTime(now.year + 1),
        initialDateRange: hasRange
            ? DateTimeRange(
                start: DateTime.parse(f.from!),
                end: DateTime.parse(f.to!),
              )
            : null,
      );
      if (r != null) notifier.setRange(iso.format(r.start), iso.format(r.end));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        children: [
          StatStrip(boxes: stats),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: DebouncedSearch(
                  hint: t.ledgerSearch,
                  onChanged: notifier.setSearch,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.outlined(
                tooltip: hasRange ? t.ledgerClearDates : t.ledgerDateRange,
                icon: Icon(
                  hasRange
                      ? Icons.event_busy_outlined
                      : Icons.date_range_rounded,
                ),
                onPressed: hasRange
                    ? () => notifier.setRange(null, null)
                    : pick,
              ),
            ],
          ),
          if (hasRange)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${f.from} → ${f.to}'),
              ),
            ),
        ],
      ),
    );
  }
}
