import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/network/api_exception.dart';

/// Cache collection for single answers the app needs offline (receipt
/// settings, open appointments). Item id = [rememberOffline] key.
const _collection = 'salon.offline_copy';

/// Online: [load] and keep a copy (per business). No internet / no answer:
/// return the last copy if there is one, else the error.
Future<T> rememberOffline<T>(
  Ref ref, {
  required String key,
  required Future<T> Function() load,
  required Object? Function(T value) toJson,
  required T Function(Object? json) fromJson,
}) async {
  final biz = ref.read(sessionProvider).value?.businessId ?? '';
  final cache = biz.isEmpty ? null : ref.read(cacheDaoProvider);
  try {
    final value = await load();
    if (cache != null) {
      await cache.replaceItem(
        biz,
        _collection,
        CacheItem(id: key, json: jsonEncode(toJson(value))),
      );
    }
    return value;
  } on ApiException catch (e) {
    final offline =
        e.type == ApiErrorType.network || e.type == ApiErrorType.timeout;
    if (!offline || cache == null) rethrow;
    final copy = await cache.getItem(biz, _collection, key);
    if (copy == null) rethrow;
    return fromJson(jsonDecode(copy.json));
  }
}
