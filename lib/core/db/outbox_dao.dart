import 'package:drift/drift.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/tables.dart';
import 'package:uuid/uuid.dart';

/// All reads/writes of the offline `outbox` table.
class OutboxDao {
  OutboxDao(this._db, this._meta);
  final AppDatabase _db;
  final MetaDao _meta;

  $OutboxTable get _t => _db.outbox;

  /// `yyyyMMdd` of [d] (local time), used in offline numbers.
  static String day(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}'
      '${d.day.toString().padLeft(2, '0')}';

  /// Saves a new offline action. Gives it a client UUID ([id] to choose it)
  /// and a local number like `OFF-1a2b-20261209-0007` (counter per business
  /// and day). Returns the saved row. Use [writeAlso] to save other rows
  /// (e.g. local stock) in the SAME transaction.
  Future<OutboxRow> enqueue({
    required String businessId,
    required String module,
    required String type,
    required String payloadJson,
    String userId = '',
    String? id,
    String? dependsOn,
    String? receiptJson,
    String numberPrefix = 'OFF',
    DateTime? now,
    Future<void> Function()? writeAlso,
  }) {
    return _db.transaction(() async {
      final at = now ?? DateTime.now();
      final device = (await _meta.deviceId()).substring(0, 4);
      final n = await _meta.nextBillNumber(businessId, day(at));
      final row = OutboxCompanion.insert(
        id: id ?? const Uuid().v4(),
        businessId: businessId,
        module: module,
        userId: Value(userId),
        type: type,
        payloadJson: payloadJson,
        localNumber:
            '$numberPrefix-$device-${day(at)}-${n.toString().padLeft(4, '0')}',
        dependsOn: Value(dependsOn),
        receiptJson: Value(receiptJson),
        createdAt: at,
        updatedAt: at,
      );
      final saved = await _db.into(_t).insertReturning(row);
      if (writeAlso != null) await writeAlso();
      return saved;
    });
  }

  Selectable<OutboxRow> _byStatus(String businessId, List<String> statuses) =>
      (_db.select(_t)
        ..where(
          (t) => t.businessId.equals(businessId) & t.status.isIn(statuses),
        )
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]));

  Future<OutboxRow?> byId(String id) =>
      (_db.select(_t)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Rows waiting to be sent (pending + syncing). For the badge.
  Stream<int> watchPendingCount(String businessId) => _byStatus(businessId, [
    OutboxStatus.pending,
    OutboxStatus.syncing,
  ]).watch().map((rows) => rows.length);

  /// Everything not on the server yet (also failed / needs check).
  /// Logout is blocked while this is > 0.
  Future<int> unsyncedCount(String businessId) async =>
      (await _byStatus(businessId, OutboxStatus.unsynced).get()).length;

  /// Failed rows, for the "Sync problems" screen.
  Stream<List<OutboxRow>> watchFailed(String businessId) =>
      _byStatus(businessId, [OutboxStatus.failed]).watch();

  /// "Sync problems": failed, needs check, and synced-with-warning rows.
  Stream<List<OutboxRow>> watchProblems(String businessId) =>
      (_db.select(_t)
            ..where(
              (t) =>
                  t.businessId.equals(businessId) &
                  (t.status.isIn([
                        OutboxStatus.failed,
                        OutboxStatus.needsCheck,
                      ]) |
                      (t.status.equals(OutboxStatus.done) &
                          t.warning.isNotNull())),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  /// Oldest pending row that may be tried now: made by [userId] (or by
  /// nobody in particular), its back-off time has passed and the temp id it
  /// depends on (if any) already has a server id.
  Future<OutboxRow?> nextDue(
    String businessId,
    DateTime now, {
    String? userId,
  }) async {
    final rows = await _byStatus(businessId, [OutboxStatus.pending]).get();
    for (final r in rows) {
      if (userId != null && r.userId.isNotEmpty && r.userId != userId) {
        continue;
      }
      final at = r.nextAttemptAt;
      if (at != null && at.isAfter(now)) continue;
      final dep = r.dependsOn;
      if (dep != null && await _resolved(businessId, dep) == null) continue;
      return r;
    }
    return null;
  }

  Future<String?> _resolved(String businessId, String tempId) async =>
      (await (_db.select(_db.idMap)..where(
                (m) =>
                    m.businessId.equals(businessId) & m.tempId.equals(tempId),
              ))
              .getSingleOrNull())
          ?.serverId;

  Future<void> _update(String id, OutboxCompanion values) =>
      (_db.update(_t)..where((t) => t.id.equals(id))).write(
        values.copyWith(updatedAt: Value(DateTime.now())),
      );

  Future<void> markSyncing(String id) =>
      _update(id, const OutboxCompanion(status: Value(OutboxStatus.syncing)));

  Future<void> markDone(
    String id, {
    String? serverId,
    String? serverNumber,
    String? warning,
  }) => _update(
    id,
    OutboxCompanion(
      status: const Value(OutboxStatus.done),
      serverId: Value(serverId),
      serverNumber: Value(serverNumber),
      warning: Value(warning),
      lastError: const Value(null),
    ),
  );

  /// Business error from the backend: the owner must fix or delete the bill.
  Future<void> markFailed(String id, String error) => _update(
    id,
    OutboxCompanion(
      status: const Value(OutboxStatus.failed),
      lastError: Value(error),
    ),
  );

  /// Sent but no answer (timeout): maybe saved on the server. Not re-sent
  /// automatically; the owner checks the web and then retries or deletes.
  Future<void> markNeedsCheck(String id, String error) => _update(
    id,
    OutboxCompanion(
      status: const Value(OutboxStatus.needsCheck),
      lastError: Value(error),
    ),
  );

  /// Network problem: try again later.
  Future<void> reschedule(
    String id, {
    required int attempts,
    required DateTime at,
  }) => _update(
    id,
    OutboxCompanion(
      status: const Value(OutboxStatus.pending),
      attempts: Value(attempts),
      nextAttemptAt: Value(at),
    ),
  );

  /// Owner pressed Retry on a failed / needs-check bill.
  Future<void> retry(String id) => _update(
    id,
    const OutboxCompanion(
      status: Value(OutboxStatus.pending),
      attempts: Value(0),
      lastError: Value(null),
      nextAttemptAt: Value(null),
    ),
  );

  /// Owner read the warning of a synced bill.
  Future<void> dismissWarning(String id) =>
      _update(id, const OutboxCompanion(warning: Value(null)));

  Future<void> updatePayload(String id, String payloadJson) =>
      _update(id, OutboxCompanion(payloadJson: Value(payloadJson)));

  /// App was killed while sending: put those rows back to pending.
  Future<void> resetStuckSyncing() =>
      (_db.update(_t)..where((t) => t.status.equals(OutboxStatus.syncing)))
          .write(const OutboxCompanion(status: Value(OutboxStatus.pending)));

  Future<void> delete(String id) =>
      (_db.delete(_t)..where((t) => t.id.equals(id))).go();

  /// Removes old finished rows (rows with an unread warning stay).
  Future<int> purgeDone({Duration olderThan = const Duration(days: 7)}) {
    final limit = DateTime.now().subtract(olderThan);
    return (_db.delete(_t)..where(
          (t) =>
              t.status.equals(OutboxStatus.done) &
              t.warning.isNull() &
              t.updatedAt.isSmallerThanValue(limit),
        ))
        .go();
  }
}
