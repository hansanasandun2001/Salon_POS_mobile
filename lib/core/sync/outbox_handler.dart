import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/network/api_client.dart';

/// What the backend gave back for a synced outbox row.
class OutboxResult {
  const OutboxResult({
    this.serverId,
    this.serverNumber,
    this.warning,
    this.mapsTempId,
  });

  final String? serverId;
  final String? serverNumber;

  /// Synced, but the owner should look (e.g. stock went below zero). Shown in
  /// "Sync problems"; the sale itself is kept.
  final String? warning;

  /// This row created something that has a temp id (offline customer): the
  /// engine stores temp id -> [serverId] so dependent bills can be sent.
  final String? mapsTempId;
}

/// What a handler may use while sending one row.
class SyncContext {
  const SyncContext({required this.api, required this.resolveTempId});

  final ApiClient api;

  /// Server id of an offline temp id (null = not synced yet).
  final Future<String?> Function(String tempId) resolveTempId;
}

/// Sends one kind of offline action to the backend. Modules implement it
/// (e.g. salon checkout) and list it in `PosModule.outboxHandlers`;
/// the core SyncEngine picks the handler by [type]. See docs/OFFLINE_SYNC.md §3.
abstract class OutboxHandler {
  const OutboxHandler();

  /// Matches `OutboxRow.type`, e.g. 'salon.checkout'.
  String get type;

  /// true when sending the row again after a timeout can never make a
  /// duplicate (the server de-duplicates). false = a timeout marks the row
  /// "needs check" instead of re-sending it (no silent double bill).
  bool get safeToResendAfterTimeout => false;

  /// Send [row] using `row.id` as the Idempotency-Key.
  /// Throw ApiException on error (the engine decides retry vs failed).
  Future<OutboxResult> send(OutboxRow row, SyncContext ctx);
}
