import 'dart:convert';

import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/core/utils/phone.dart';

/// Outbox type of a customer made offline (name + phone).
const salonCustomerType = 'salon.customer';

/// Sends a customer made offline. Its outbox id is the temp id (`tmp-...`)
/// that offline bills may use; the engine maps it to the server id.
/// If the phone already exists on the server, the existing customer is used
/// (no duplicate, BACKEND_QUESTIONS Part 12 A5).
class SalonCustomerHandler extends OutboxHandler {
  const SalonCustomerHandler();

  static const _base = '/api/v1/salon/customers';

  @override
  String get type => salonCustomerType;

  /// Re-sending after a timeout can at worst find the same phone again.
  @override
  bool get safeToResendAfterTimeout => true;

  @override
  Future<OutboxResult> send(OutboxRow row, SyncContext ctx) async {
    final body = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    final phone = '${body['phone'] ?? ''}';
    try {
      final raw = await ctx.api.post<dynamic>(
        _base,
        data: body,
        headers: {'Idempotency-Key': row.id},
      );
      final id = _idOf(raw);
      if (id.isNotEmpty) return OutboxResult(serverId: id, mapsTempId: row.id);
    } on ApiException catch (e) {
      // "Phone already exists" (400 / 409 / 422): link to that customer.
      if (e.type != ApiErrorType.validation) rethrow;
      final existing = await _findByPhone(ctx, phone);
      if (existing == null) rethrow;
      return OutboxResult(serverId: existing, mapsTempId: row.id);
    }
    // Saved, but the answer had no id: find it by phone.
    final found = await _findByPhone(ctx, phone);
    return OutboxResult(serverId: found, mapsTempId: row.id);
  }

  static String _idOf(Object? raw) {
    if (raw is! Map<String, dynamic>) return '';
    final direct = J.str(raw, ['id', 'customer_id']);
    if (direct.isNotEmpty) return direct;
    return J.str(J.map(raw, ['data', 'customer']), ['id']);
  }

  Future<String?> _findByPhone(SyncContext ctx, String phone) async {
    if (phone.isEmpty) return null;
    final raw = await ctx.api.get<dynamic>(
      _base,
      query: {'page': 1, 'page_size': 20, 'search': phone},
    );
    final items = raw is Map<String, dynamic>
        ? J.list(raw, ['items', 'data'])
        : (raw is List ? raw.whereType<Map<String, dynamic>>().toList() : []);
    final want = Phone.formatCleanPhone(phone);
    for (final c in items) {
      if (Phone.formatCleanPhone(J.str(c, ['phone'])) == want) {
        final id = J.str(c, ['id']);
        if (id.isNotEmpty) return id;
      }
    }
    return null;
  }
}
