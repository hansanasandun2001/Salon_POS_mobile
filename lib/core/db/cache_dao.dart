import 'package:drift/drift.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/meta_dao.dart';

/// One item to store in the cache.
class CacheItem {
  const CacheItem({
    required this.id,
    required this.json,
    this.searchText = '',
    this.sortKey = '',
  });

  final String id;
  final String json;
  final String searchText;
  final String sortKey;
}

/// Offline read-only copy of backend lists. See docs/OFFLINE_SYNC.md §2.
class CacheDao {
  CacheDao(this._db, this._meta);

  final AppDatabase _db;
  final MetaDao _meta;

  /// Replaces the whole collection in one transaction.
  Future<void> replaceCollection(
    String businessId,
    String collection,
    List<CacheItem> items,
  ) {
    return _db.transaction(() async {
      final t = _db.cacheEntries;
      await (_db.delete(t)..where(
            (r) =>
                r.businessId.equals(businessId) &
                r.collection.equals(collection),
          ))
          .go();
      final now = DateTime.now();
      await _db.batch((b) {
        b.insertAll(t, [
          for (final i in items)
            CacheEntriesCompanion.insert(
              businessId: businessId,
              collection: collection,
              itemId: i.id,
              json: i.json,
              searchText: Value(i.searchText.toLowerCase()),
              sortKey: Value(i.sortKey),
              updatedAt: now,
            ),
        ]);
      });
      await _meta.set(
        'cache_synced_at.$businessId.$collection',
        now.toIso8601String(),
      );
    });
  }

  /// Items of a collection (optionally filtered by [search]), sorted by sortKey.
  Stream<List<CacheEntry>> watchCollection(
    String businessId,
    String collection, {
    String search = '',
  }) {
    final q = _db.select(_db.cacheEntries)
      ..where((r) {
        var cond =
            r.businessId.equals(businessId) & r.collection.equals(collection);
        final s = search.trim().toLowerCase();
        if (s.isNotEmpty) cond = cond & r.searchText.like('%$s%');
        return cond;
      })
      ..orderBy([(r) => OrderingTerm.asc(r.sortKey)]);
    return q.watch();
  }

  Future<CacheEntry?> getItem(
    String businessId,
    String collection,
    String itemId,
  ) =>
      (_db.select(_db.cacheEntries)..where(
            (r) =>
                r.businessId.equals(businessId) &
                r.collection.equals(collection) &
                r.itemId.equals(itemId),
          ))
          .getSingleOrNull();

  /// Inserts or replaces ONE item (other items of the collection stay).
  Future<void> replaceItem(String businessId, String collection, CacheItem i) =>
      _db
          .into(_db.cacheEntries)
          .insertOnConflictUpdate(
            CacheEntriesCompanion.insert(
              businessId: businessId,
              collection: collection,
              itemId: i.id,
              json: i.json,
              searchText: Value(i.searchText.toLowerCase()),
              sortKey: Value(i.sortKey),
              updatedAt: DateTime.now(),
            ),
          );

  /// All items of a collection once (offline fallback of a list).
  Future<List<CacheEntry>> items(String businessId, String collection) =>
      watchCollection(businessId, collection).first;

  /// Replaces the JSON of one item (e.g. local stock after an offline sale).
  /// Does nothing if the item is not cached.
  Future<void> putItemJson(
    String businessId,
    String collection,
    String itemId,
    String json,
  ) =>
      (_db.update(_db.cacheEntries)..where(
            (r) =>
                r.businessId.equals(businessId) &
                r.collection.equals(collection) &
                r.itemId.equals(itemId),
          ))
          .write(
            CacheEntriesCompanion(
              json: Value(json),
              updatedAt: Value(DateTime.now()),
            ),
          );

  /// When this collection was last refreshed (for "Updated 10 min ago").
  Future<DateTime?> syncedAt(String businessId, String collection) async {
    final v = await _meta.get('cache_synced_at.$businessId.$collection');
    return v == null ? null : DateTime.tryParse(v);
  }
}
