import 'dart:convert';

import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/modules/salon/features/checkout/data/offline_checkout.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';

/// Warning codes kept on a synced bill (shown in "Sync problems").
const warnStockNegative = 'stock_negative';
const warnPriceChanged = 'price_changed';

/// Sends one offline sale (BACKEND_QUESTIONS Part 12 A):
/// `Idempotency-Key: <row id>` and `client_created_at` = when it was sold.
/// A timeout is NOT re-sent automatically until the backend confirms the
/// key (owner decision 2026-12-09): the row becomes "needs check".
class SalonCheckoutHandler extends OutboxHandler {
  const SalonCheckoutHandler();

  @override
  String get type => salonCheckoutType;

  @override
  bool get safeToResendAfterTimeout => false;

  @override
  Future<OutboxResult> send(OutboxRow row, SyncContext ctx) async {
    final payload = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    final body = Map<String, dynamic>.from(payload['body'] as Map);
    final cust = body['customer_id'] as String?;
    if (cust != null && cust.startsWith('tmp-')) {
      final real = await ctx.resolveTempId(cust);
      if (real == null) {
        // Should not happen (the engine waits for the customer first).
        throw const ApiException(
          type: ApiErrorType.validation,
          message: 'The offline customer is not synced yet.',
        );
      }
      body['customer_id'] = real;
    }
    body['client_created_at'] = row.createdAt.toUtc().toIso8601String();
    final raw = await ctx.api.post<Map<String, dynamic>>(
      payload['path'] as String,
      data: body,
      headers: {'Idempotency-Key': row.id},
    );
    final inv = Invoice.fromJson(raw);
    return OutboxResult(
      serverId: inv.id,
      serverNumber: inv.number,
      warning: warningsOf(raw, inv, payload['expected_total']),
    );
  }

  /// Stock went below zero (server warning) and / or the server total is not
  /// what the customer paid offline. null = nothing to report.
  static String? warningsOf(
    Map<String, dynamic> raw,
    Invoice inv,
    Object? expectedTotal,
  ) {
    final codes = <String>{
      for (final w in J.list(raw, ['warnings']))
        if (J.str(w, ['code']) == warnStockNegative) warnStockNegative,
    };
    if (expectedTotal is num && (inv.total - expectedTotal).abs() >= 0.01) {
      codes.add(warnPriceChanged);
    }
    return codes.isEmpty ? null : codes.join(',');
  }
}
