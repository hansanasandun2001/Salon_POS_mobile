import 'package:pos/core/db/app_database.dart';
import 'package:uuid/uuid.dart';

/// Tiny key/value helpers on the `meta` table.
class MetaDao {
  MetaDao(this._db);

  final AppDatabase _db;

  Future<String?> get(String key) async {
    final row = await (_db.select(
      _db.meta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> set(String key, String value) => _db
      .into(_db.meta)
      .insertOnConflictUpdate(MetaCompanion.insert(key: key, value: value));

  /// Random id of this phone, created once.
  Future<String> deviceId() async {
    final existing = await get('device_id');
    if (existing != null) return existing;
    final id = const Uuid().v4();
    await set('device_id', id);
    return id;
  }

  /// Next offline bill counter for a business on [day] (`yyyyMMdd`):
  /// 1, 2, 3 ... Call inside a transaction.
  Future<int> nextBillNumber(String businessId, String day) async {
    final key = 'bill_counter.$businessId.$day';
    final next = (int.tryParse(await get(key) ?? '') ?? 0) + 1;
    await set(key, '$next');
    return next;
  }
}
