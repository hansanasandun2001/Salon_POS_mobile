import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';

/// Refunds of a bill (BACKEND_QUESTIONS Part 12 B). API version + a fake for
/// tests; the button is hidden in releases until the backend answers.
abstract interface class RefundRepository {
  /// Earlier refunds of [invoiceId] (empty if none or not known).
  Future<List<Refund>> history(String invoiceId);

  /// Sends the refund. [reason] is the full reason text. Returns it as saved.
  Future<Refund> refund(RefundRequest request, {required String reason});
}
