import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/dashboard/chart_card.dart';
import 'package:pos/core/widgets/dashboard/ranked_progress_list.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/widgets/section_async.dart';

/// Card with a progress-bar list (top services / products / payment types).
/// [toRow] turns one backend item into (name, number).
class RankedSection<T> extends ConsumerWidget {
  const RankedSection({
    super.key,
    required this.title,
    required this.data,
    required this.toRow,
    required this.color,
    this.format,
  });

  final String title;
  final FutureProvider<List<T>> data;
  final (String, num) Function(T item) toRow;
  final Color color;
  final String Function(num)? format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ChartCard(
      title: title,
      child: SectionAsync<List<T>>(
        value: ref.watch(data),
        onRetry: () => ref.invalidate(data),
        isEmpty: (list) => list.isEmpty,
        builder: (list) => RankedProgressList(
          color: color,
          items: RankedProgressList.fromCounts([
            for (final i in list) toRow(i),
          ], format: format),
        ),
      ),
    );
  }
}
