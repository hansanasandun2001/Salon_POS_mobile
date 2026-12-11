import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/sync/sync_engine.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/modules/module_registry.dart';

/// The one SyncEngine of the app (handlers of every POS module).
final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(
    outbox: ref.watch(outboxDaoProvider),
    ids: ref.watch(idMapDaoProvider),
    api: ref.watch(apiClientProvider),
    handlers: ref.watch(outboxHandlersProvider).values.toList(),
    // Read at call time: a logout / business switch stops a running sync.
    businessId: () {
      final id = ref.read(sessionProvider).value?.businessId;
      return (id == null || id.isEmpty) ? null : id;
    },
    userId: () => ref.read(sessionProvider).value?.userId,
  );
});

/// State shown in the UI ("Syncing…", last result).
class SyncStatus {
  const SyncStatus({this.running = false, this.last});
  final bool running;
  final SyncRunResult? last;
}

/// Starts sync runs (docs/OFFLINE_SYNC.md §3): on start (logged in), when the
/// phone comes back online, every 3 minutes while something waits, right
/// after an offline sale ([syncSoon]) and from "Sync now" ([syncNow]).
class SyncRunner extends Notifier<SyncStatus> {
  static const interval = Duration(minutes: 3);
  Timer? _timer;

  @override
  SyncStatus build() {
    ref.onDispose(() => _timer?.cancel());
    // Back online -> run.
    ref.listen<AsyncValue<bool>>(isOnlineProvider, (prev, next) {
      if (next.value == true && prev?.value != true) unawaited(syncNow());
    });
    // Logged in / switched business -> run for that business.
    ref.listen(sessionProvider.select((s) => s.value?.businessId), (_, id) {
      if (id != null && id.isNotEmpty) unawaited(syncNow());
    });
    // First run right after build (state must exist before syncNow).
    Future.microtask(syncNow);
    _timer = Timer.periodic(interval, (_) => unawaited(_tick()));
    return const SyncStatus();
  }

  Future<void> _tick() async {
    final pending = ref.read(pendingCountProvider).value ?? 0;
    if (pending > 0) await syncNow();
  }

  /// Right after an offline sale: try at once (it may be back online).
  void syncSoon() => unawaited(syncNow());

  /// [manual] = the user pressed "Sync now" / "Send again": skip back-off.
  Future<SyncRunResult> syncNow({bool manual = false}) async {
    final engine = ref.read(syncEngineProvider);
    if (engine.isRunning) return const SyncRunResult(SyncStop.skipped);
    state = SyncStatus(running: true, last: state.last);
    try {
      final r = await engine.run(now: manual);
      if (r.sent > 0 || r.failed > 0) {
        AppLogger.d('sync: sent ${r.sent}, failed ${r.failed}', tag: 'sync');
      }
      state = SyncStatus(last: r);
      return r;
    } catch (e, st) {
      AppLogger.e('sync run failed', error: e, stackTrace: st, tag: 'sync');
      state = SyncStatus(last: state.last);
      return const SyncRunResult(SyncStop.network);
    }
  }
}

final syncRunnerProvider = NotifierProvider<SyncRunner, SyncStatus>(
  SyncRunner.new,
);

/// Sync problems (failed, needs check, synced with warning) of the active
/// business, for the badge and the "Sync problems" screen.
final syncProblemCountProvider = StreamProvider<int>((ref) {
  final id = ref.watch(sessionProvider).value?.businessId;
  if (id == null || id.isEmpty) return Stream.value(0);
  return ref
      .watch(outboxDaoProvider)
      .watchProblems(id)
      .map((rows) => rows.length);
});
