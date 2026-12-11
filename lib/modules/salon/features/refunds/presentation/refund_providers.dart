import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/modules/salon/features/refunds/data/api_refund_repository.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';

/// Earlier refunds of one bill.
final refundHistoryProvider = FutureProvider.autoDispose
    .family<List<Refund>, String>(
      (ref, invoiceId) =>
          ref.watch(refundRepositoryProvider).history(invoiceId),
    );
