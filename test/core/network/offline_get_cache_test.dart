import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/network/offline_get_cache.dart';
import 'package:pos/core/network/token_store.dart';

class _MemCache implements OfflineGetCache {
  final data = <String, Object?>{};
  @override
  Future<void> save(String key, Object? d) async => data[key] = d;
  @override
  Future<Object?> read(String key) async => data[key];
}

/// Answers JSON while [online], else fails like "no connection".
class _Adapter implements HttpClientAdapter {
  bool online = true;
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    if (!online) {
      throw DioException.connectionError(requestOptions: o, reason: 'offline');
    }
    return ResponseBody.fromString(
      jsonEncode({
        'items': [
          {'id': 'c1', 'name': 'Nimali'},
        ],
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Adapter adapter;
  late _MemCache cache;
  late ApiClient api;

  setUp(() {
    adapter = _Adapter();
    cache = _MemCache();
    final dio = Dio()..httpClientAdapter = adapter;
    api = ApiClient(
      tokens: MemoryTokenStore(),
      offlineCache: cache,
      baseUrl: 'https://x.test',
      dio: dio,
    );
  });

  test('a salon list read online is shown again offline', () async {
    const path = '/api/v1/salon/customers';
    final q = {'page': 1, 'page_size': 20};
    final online = await api.get<Map<String, dynamic>>(path, query: q);
    await Future<void>.delayed(Duration.zero);
    adapter.online = false;
    final offline = await api.get<Map<String, dynamic>>(path, query: q);
    expect(offline, online);
    // Another page / filter was never read: the real error.
    expect(
      api.get<Map<String, dynamic>>(path, query: {'page': 2}),
      throwsA(isA<ApiException>()),
    );
  });

  test('auth and files are never kept', () async {
    await api.get<Map<String, dynamic>>('/api/v1/auth/me');
    await Future<void>.delayed(Duration.zero);
    expect(cache.data, isEmpty);
    expect(ApiClient.keepsOfflineCopy('/api/v1/salon/invoices/x/pdf'), isFalse);
  });
}
