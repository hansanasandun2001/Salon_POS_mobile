import 'dart:convert';

import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/network/offline_get_cache.dart';
import 'package:pos/core/utils/logger.dart';

/// [OfflineGetCache] in the local DB, per business (cleared at logout with
/// the rest of the cache).
class DbOfflineGetCache implements OfflineGetCache {
  DbOfflineGetCache(this._cache, this._businessId);
  final CacheDao _cache;
  final String _businessId;

  static const collection = 'http.get';

  @override
  Future<void> save(String key, Object? data) async {
    try {
      await _cache.replaceItem(
        _businessId,
        collection,
        CacheItem(id: key, json: jsonEncode(data)),
      );
    } catch (e, st) {
      AppLogger.e(
        'offline copy not saved',
        error: e,
        stackTrace: st,
        tag: 'cache',
      );
    }
  }

  @override
  Future<Object?> read(String key) async {
    try {
      final e = await _cache.getItem(_businessId, collection, key);
      return e == null ? null : jsonDecode(e.json);
    } catch (e, st) {
      AppLogger.e(
        'offline copy not read',
        error: e,
        stackTrace: st,
        tag: 'cache',
      );
      return null;
    }
  }
}
