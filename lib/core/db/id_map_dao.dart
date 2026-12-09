import 'package:drift/drift.dart';
import 'package:pos/core/db/app_database.dart';

/// Temp id (made offline) -> server id (after sync). See [IdMap].
class IdMapDao {
  IdMapDao(this._db);
  final AppDatabase _db;

  Future<void> put(String businessId, String tempId, String serverId) => _db
      .into(_db.idMap)
      .insertOnConflictUpdate(
        IdMapCompanion.insert(
          businessId: businessId,
          tempId: tempId,
          serverId: serverId,
        ),
      );

  /// Server id of [tempId], or null while it is not synced yet.
  Future<String?> resolve(String businessId, String tempId) async =>
      (await (_db.select(_db.idMap)..where(
                (m) =>
                    m.businessId.equals(businessId) & m.tempId.equals(tempId),
              ))
              .getSingleOrNull())
          ?.serverId;
}
