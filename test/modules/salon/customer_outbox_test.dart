import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/modules/salon/features/customers/data/customer_outbox_handler.dart';

/// Fake server with one existing customer (phone 0771234567).
class _Api implements ApiClient {
  bool duplicate = false;
  Map<String, dynamic>? headers;
  @override
  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? headers,
    Duration? receiveTimeout,
  }) async {
    this.headers = headers;
    if (duplicate) {
      throw const ApiException(
        type: ApiErrorType.validation,
        message: 'Phone already exists',
      );
    }
    return {'id': 'new-1', 'name': 'Nimali'} as T;
  }

  @override
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    cancelToken,
  }) async => {
    'items': [
      {'id': 'old-7', 'phone': '+94771234567'},
    ],
  } as T;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

OutboxRow _row(String phone) => OutboxRow(
  id: 'tmp-abc',
  businessId: 'b1',
  userId: 'u1',
  module: 'salon',
  type: salonCustomerType,
  payloadJson: jsonEncode({'name': 'Nimali', 'phone': phone}),
  localNumber: 'OFFC-ab12-20261209-0001',
  status: 'pending',
  attempts: 0,
  createdAt: DateTime(2026, 12, 9),
  updatedAt: DateTime(2026, 12, 9),
);

SyncContext _ctx(ApiClient api) =>
    SyncContext(api: api, resolveTempId: (_) async => null);

void main() {
  test(
    'new customer: created with the idempotency key, temp id mapped',
    () async {
      final api = _Api();
      final r = await const SalonCustomerHandler().send(
        _row('0770000000'),
        _ctx(api),
      );
      expect(api.headers, {'Idempotency-Key': 'tmp-abc'});
      expect(r.serverId, 'new-1');
      expect(r.mapsTempId, 'tmp-abc');
    },
  );

  test(
    'phone already on the server: linked to that customer, no duplicate',
    () async {
      final api = _Api()..duplicate = true;
      final r = await const SalonCustomerHandler().send(
        _row('0771234567'),
        _ctx(api),
      );
      expect(r.serverId, 'old-7');
      expect(r.mapsTempId, 'tmp-abc');
    },
  );

  test('other validation error (phone not found) is reported', () async {
    final api = _Api()..duplicate = true;
    expect(
      const SalonCustomerHandler().send(_row('0779999999'), _ctx(api)),
      throwsA(isA<ApiException>()),
    );
  });
}
