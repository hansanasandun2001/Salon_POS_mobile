import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/id_map_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/core/utils/logger.dart';

/// How one sync run ended.
enum SyncStop {
  /// Nothing (more) to send.
  done,

  /// Internet / server trouble: the rest waits for the next run.
  network,

  /// Session expired: nothing sent until the user logs in again.
  unauthorized,

  /// No business / another run is busy.
  skipped,
}

class SyncRunResult {
  const SyncRunResult(this.stop, {this.sent = 0, this.failed = 0});
  final SyncStop stop;
  final int sent;
  final int failed;
}

/// Sends offline rows to the backend, oldest first, one at a time
/// (docs/OFFLINE_SYNC.md §3). Only rows of [businessId] are touched, so
/// bills of another business / login are never sent with this token.
class SyncEngine {
  SyncEngine({
    required this.outbox,
    required this.ids,
    required this.api,
    required List<OutboxHandler> handlers,
    required this.businessId,
    this.userId,
    DateTime Function()? clock,
  }) : _handlers = {for (final h in handlers) h.type: h},
       _clock = clock ?? DateTime.now;

  final OutboxDao outbox;
  final IdMapDao ids;
  final ApiClient api;

  /// Active business (null = logged out).
  final String? Function() businessId;

  /// Logged-in user: only their rows are sent (null = no check).
  final String? Function()? userId;
  final Map<String, OutboxHandler> _handlers;
  final DateTime Function() _clock;

  bool _running = false;
  bool get isRunning => _running;

  /// Server errors (5xx) after this many tries -> "failed" (owner decides).
  /// Network errors (no internet) never fail a bill: it just waits.
  static const maxServerAttempts = 6;

  /// Wait before try n+1: 30 s, 1 m, 2 m, 5 m, 10 m, then 30 m.
  static Duration backoff(int attempts) => switch (attempts) {
    <= 1 => const Duration(seconds: 30),
    2 => const Duration(minutes: 1),
    3 => const Duration(minutes: 2),
    4 => const Duration(minutes: 5),
    5 => const Duration(minutes: 10),
    _ => const Duration(minutes: 30),
  };

  /// One sync run. Extra calls while a run is busy do nothing.
  /// [now] = the user pressed "Sync now": rows waiting for their back-off
  /// time are tried at once (found in the 1.2.0 offline day: two bills kept
  /// waiting although the user pressed Sync now).
  Future<SyncRunResult> run({bool now = false}) async {
    final biz = businessId();
    if (_running || biz == null || biz.isEmpty) {
      return const SyncRunResult(SyncStop.skipped);
    }
    _running = true;
    var sent = 0;
    var failed = 0;
    try {
      await outbox.resetStuckSyncing();
      final ctx = SyncContext(
        api: api,
        resolveTempId: (t) => ids.resolve(biz, t),
      );
      while (true) {
        // The user may have logged out / switched business meanwhile.
        if (businessId() != biz) {
          return SyncRunResult(SyncStop.skipped, sent: sent);
        }
        final row = await outbox.nextDue(
          biz,
          now ? _clock().add(const Duration(days: 1)) : _clock(),
          userId: userId?.call(),
        );
        if (row == null) break;
        final handler = _handlers[row.type];
        if (handler == null) {
          await outbox.markFailed(row.id, 'No sender for ${row.type}');
          failed++;
          continue;
        }
        await outbox.markSyncing(row.id);
        try {
          final r = await handler.send(row, ctx);
          if (r.mapsTempId != null && r.serverId != null) {
            await ids.put(biz, r.mapsTempId!, r.serverId!);
          }
          await outbox.markDone(
            row.id,
            serverId: r.serverId,
            serverNumber: r.serverNumber,
            warning: r.warning,
          );
          sent++;
        } on ApiException catch (e) {
          final stop = await _onError(row, handler, e);
          if (stop != null) {
            return SyncRunResult(stop, sent: sent, failed: failed);
          }
          failed++;
        } catch (e, st) {
          AppLogger.e(
            'sync: unexpected error',
            error: e,
            stackTrace: st,
            tag: 'sync',
          );
          await outbox.markFailed(row.id, '$e');
          failed++;
        }
      }
      return SyncRunResult(SyncStop.done, sent: sent, failed: failed);
    } finally {
      _running = false;
    }
  }

  /// Returns why the run must stop, or null to go on with the next row.
  Future<SyncStop?> _onError(
    OutboxRow row,
    OutboxHandler handler,
    ApiException e,
  ) async {
    final tries = row.attempts + 1;
    Future<void> later() => outbox.reschedule(
      row.id,
      attempts: tries,
      at: _clock().add(backoff(tries)),
    );
    switch (e.type) {
      case ApiErrorType.network || ApiErrorType.cancelled:
        // The request did not reach the server: always safe to send again.
        await later();
        return SyncStop.network;
      case ApiErrorType.timeout:
        if (handler.safeToResendAfterTimeout) {
          await later();
        } else {
          await outbox.markNeedsCheck(row.id, e.message);
        }
        return SyncStop.network;
      case ApiErrorType.server || ApiErrorType.rateLimited:
        if (tries >= maxServerAttempts) {
          await outbox.markFailed(row.id, e.message);
        } else {
          await later();
        }
        return SyncStop.network;
      case ApiErrorType.unauthorized:
        await outbox.reschedule(row.id, attempts: row.attempts, at: _clock());
        return SyncStop.unauthorized;
      case ApiErrorType.validation ||
          ApiErrorType.forbidden ||
          ApiErrorType.notFound ||
          ApiErrorType.unknown:
        await outbox.markFailed(row.id, e.message);
        return null;
    }
  }
}
