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

  /// Saves a new offline action. Gives it a client UUID and a local number
  /// like `OFF-1a2b-0007`. Returns the saved row.
  Future<OutboxRow> enqueue({
    required String businessId,
    required String module,
    required String type,
    required String payloadJson,
  }) {
    return _db.transaction(() async {
      final device = (await _meta.deviceId()).substring(0, 4);
      final n = await _meta.nextBillNumber(businessId);
      final now = DateTime.now();
      final row = OutboxCompanion.insert(
        id: const Uuid().v4(),
        businessId: businessId,
        module: module,
        type: type,
        payloadJson: payloadJson,
        localNumber: 'OFF-$device-${n.toString().padLeft(4, '0')}',
        createdAt: now,
        updatedAt: now,
      );
      return _db.into(_t).insertReturning(row);
    });
  }

  Selectable<OutboxRow> _byStatus(String businessId, List<String> statuses) =>
      (_db.select(_t)
        ..where((t) => t.businessId.equals(businessId) & t.status.isIn(statuses))
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]));

  /// Number of bills not yet synced (pending + syncing). For the badge.
  Stream<int> watchPendingCount(String businessId) =>
      _byStatus(businessId, [OutboxStatus.pending, OutboxStatus.syncing])
          .watch()
          .map((rows) => rows.length);

  /// Failed rows, for the "Sync problems" screen.
  Stream<List<OutboxRow>> watchFailed(String businessId) =>
      _byStatus(businessId, [OutboxStatus.failed]).watch();

  /// Oldest pending row that is allowed to be tried now.
  Future<OutboxRow?> nextDue(String businessId, DateTime now) async {
    final rows = await _byStatus(businessId, [OutboxStatus.pending]).get();
    for (final r in rows) {
      final at = r.nextAttemptAt;
      if (at == null || !at.isAfter(now)) return r;
    }
    return null;
  }

  Future<void> _update(String id, OutboxCompanion values) =>
      (_db.update(_t)..where((t) => t.id.equals(id))).write(
        values.copyWith(updatedAt: Value(DateTime.now())),
      );

  Future<void> markSyncing(String id) =>
      _update(id, const OutboxCompanion(status: Value(OutboxStatus.syncing)));

  Future<void> markDone(String id, {String? serverId, String? serverNumber}) =>
      _update(
        id,
        OutboxCompanion(
          status: const Value(OutboxStatus.done),
          serverId: Value(serverId),
          serverNumber: Value(serverNumber),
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

  /// Network problem: try again later.
  Future<void> reschedule(String id, {required int attempts, required DateTime at}) =>
      _update(
        id,
        OutboxCompanion(
          status: const Value(OutboxStatus.pending),
          attempts: Value(attempts),
          nextAttemptAt: Value(at),
        ),
      );

  /// Owner pressed Retry on a failed bill.
  Future<void> retry(String id) => _update(
        id,
        const OutboxCompanion(
          status: Value(OutboxStatus.pending),
          attempts: Value(0),
          lastError: Value(null),
          nextAttemptAt: Value(null),
        ),
      );

  Future<void> updatePayload(String id, String payloadJson) =>
      _update(id, OutboxCompanion(payloadJson: Value(payloadJson)));

  /// App was killed while sending: put those rows back to pending.
  Future<void> resetStuckSyncing() =>
      (_db.update(_t)..where((t) => t.status.equals(OutboxStatus.syncing)))
          .write(const OutboxCompanion(status: Value(OutboxStatus.pending)));

  Future<void> delete(String id) =>
      (_db.delete(_t)..where((t) => t.id.equals(id))).go();

  /// Removes old finished rows.
  Future<int> purgeDone({Duration olderThan = const Duration(days: 7)}) {
    final limit = DateTime.now().subtract(olderThan);
    return (_db.delete(_t)
          ..where((t) =>
              t.status.equals(OutboxStatus.done) &
              t.updatedAt.isSmallerThanValue(limit)))
        .go();
  }
}
