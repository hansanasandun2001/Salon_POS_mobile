import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_repository.dart';

/// `POST /invoices/{id}/refund {amount, reason, payment_id?}` (live today) plus
/// `items` and `method`, which the backend ignores until it supports them
/// (BACKEND_QUESTIONS Part 12 B7). History: `refunds` of `GET /invoices/{id}`.
class ApiRefundRepository implements RefundRepository {
  const ApiRefundRepository(this._client);
  final ApiClient _client;

  static String _base(String id) => '/api/v1/salon/invoices/$id';

  @override
  Future<List<Refund>> history(String invoiceId) async {
    final raw = await _client.get<Map<String, dynamic>>(_base(invoiceId));
    return J.list(raw, ['refunds']).map(Refund.fromJson).toList();
  }

  @override
  Future<Refund> refund(RefundRequest r, {required String reason}) async {
    final raw = await _client.post<dynamic>(
      '${_base(r.invoiceId)}/refund',
      data: {
        'amount': r.amount,
        'reason': reason,
        'method': r.method,
        'items': [
          for (final l in r.lines)
            if (l.quantity > 0)
              {
                'name': l.name,
                'quantity': l.quantity,
                'unit_price': l.unitPrice,
              },
        ],
      },
    );
    return raw is Map<String, dynamic>
        ? Refund.fromJson(raw)
        : Refund(id: '', amount: r.amount, reason: reason, method: r.method);
  }
}

/// For tests and the widget gallery only: keeps refunds in memory.
class FakeRefundRepository implements RefundRepository {
  final saved = <String, List<Refund>>{};

  @override
  Future<List<Refund>> history(String invoiceId) async =>
      saved[invoiceId] ?? const [];

  @override
  Future<Refund> refund(RefundRequest r, {required String reason}) async {
    final x = Refund(
      id: 'rf-${(saved[r.invoiceId]?.length ?? 0) + 1}',
      amount: r.amount,
      reason: reason,
      method: r.method,
      createdAt: DateTime.now().toIso8601String(),
    );
    (saved[r.invoiceId] ??= []).add(x);
    return x;
  }
}

final refundRepositoryProvider = Provider<RefundRepository>(
  (ref) => ApiRefundRepository(ref.watch(apiClientProvider)),
);
