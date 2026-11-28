import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/network/api_client.dart';

/// What the backend gave back for a synced outbox row.
class OutboxResult {
  const OutboxResult({this.serverId, this.serverNumber});

  final String? serverId;
  final String? serverNumber;
}

/// Sends one kind of offline action to the backend. Modules implement it
/// (e.g. salon checkout) and list it in `PosModule.outboxHandlers`;
/// the core SyncEngine picks the handler by [type]. See docs/OFFLINE_SYNC.md §3.
abstract class OutboxHandler {
  const OutboxHandler();

  /// Matches `OutboxRow.type`, e.g. 'salon.checkout'.
  String get type;

  /// Send [row] using `row.id` as the Idempotency-Key.
  /// Throw ApiException on error (the engine decides retry vs failed).
  Future<OutboxResult> send(OutboxRow row, ApiClient api);
}
