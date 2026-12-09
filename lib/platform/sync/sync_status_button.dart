import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/sync/offline_bills_page.dart';
import 'package:pos/platform/sync/sync_providers.dart';

/// Header icon with the number of offline bills waiting or with a problem.
/// Hidden when there are none. Opens "Offline bills".
class SyncStatusButton extends ConsumerWidget {
  const SyncStatusButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(pendingCountProvider).value ?? 0;
    final problems = ref.watch(syncProblemCountProvider).value ?? 0;
    final count = waiting + problems;
    if (count == 0) return const SizedBox.shrink();
    final running = ref.watch(syncRunnerProvider).running;
    return IconButton(
      tooltip: AppLocalizations.of(context).syncButton(count),
      visualDensity: VisualDensity.compact,
      icon: Badge(
        label: Text('$count'),
        backgroundColor: problems > 0
            ? Theme.of(context).colorScheme.error
            : null,
        child: Icon(running ? Icons.sync_rounded : Icons.cloud_upload_outlined),
      ),
      onPressed: () => pushPage<void>(context, const OfflineBillsPage()),
    );
  }
}
