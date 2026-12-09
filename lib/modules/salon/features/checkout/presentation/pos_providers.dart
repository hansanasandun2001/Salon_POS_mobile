import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/modules/salon/shared/offline_copy.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/modules/salon/features/checkout/data/offline_checkout.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/shared/catalog_providers.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(ref.watch(apiClientProvider)),
);

/// Offline side of the POS for the active business (null = logged out).
final offlineCheckoutStoreProvider = Provider<OfflineCheckoutStore?>((ref) {
  final s = ref.watch(sessionProvider).value;
  final biz = s?.businessId;
  if (biz == null || biz.isEmpty) return null;
  return OfflineCheckoutStore(
    outbox: ref.watch(outboxDaoProvider),
    cache: ref.watch(cacheDaoProvider),
    businessId: biz,
    userId: s!.userId,
  );
});

/// Online: [load] and remember the list for offline use. No internet (or no
/// answer): the last remembered list, if there is one.
Future<List<CartLine>> _withOfflineCopy(
  Ref ref,
  String collection,
  Future<List<CartLine>> Function() load,
) async {
  final store = ref.read(offlineCheckoutStoreProvider);
  try {
    final lines = await load();
    if (store != null) await store.saveLines(collection, lines);
    return lines;
  } on ApiException catch (e) {
    final offline =
        e.type == ApiErrorType.network || e.type == ApiErrorType.timeout;
    if (offline && store != null) {
      final cached = await store.cachedLines(collection);
      if (cached.isNotEmpty) return cached;
    }
    rethrow;
  }
}

/// Active services as cart lines ("Extra Services" tab).
final serviceLinesProvider = FutureProvider.autoDispose<List<CartLine>>(
  (ref) => _withOfflineCopy(ref, posServicesCollection, () async {
    final items = await ref.watch(activeServicesProvider.future);
    return [
      for (final s in items)
        CartLine(
          id: s.id,
          name: s.name,
          unitPrice: s.price,
          isProduct: false,
          category: s.category,
        ),
    ];
  }),
);

/// Active products as cart lines, limited by stock ("Retail Products" tab).
final productLinesProvider = FutureProvider.autoDispose<List<CartLine>>(
  (ref) => _withOfflineCopy(ref, posProductsCollection, () async {
    final items = await ref.watch(sellableProductsProvider.future);
    return [
      for (final p in items)
        CartLine(
          id: p.id,
          name: p.name,
          unitPrice: p.sellingPrice,
          isProduct: true,
          maxQuantity: p.stock,
          category: p.category,
          sku: p.sku,
        ),
    ];
  }),
);

/// Bookings that can still be paid (Approved / In Progress, no invoice).
/// Kept offline too, so a booked customer can be checked out without internet.
final openAppointmentsProvider = FutureProvider.autoDispose<List<Appointment>>(
  (ref) => rememberOffline(
    ref,
    key: 'pos.open_appointments',
    load: () async {
      final repo = ref.watch(appointmentsRepositoryProvider);
      final pages = await Future.wait([
        repo.list(page: 1, pageSize: 50, status: AppointmentStatus.approved),
        repo.list(page: 1, pageSize: 50, status: AppointmentStatus.inProgress),
      ]);
      return [
        for (final p in pages)
          for (final a in p.items)
            if (a.canCheckout) a,
      ];
    },
    toJson: (list) => [for (final a in list) a.toJson()],
    fromJson: (j) => [
      for (final a in (j! as List).cast<Map<String, dynamic>>())
        Appointment.fromJson(a),
    ],
  ),
);

/// Catalog filter: matches name, SKU or category (case-insensitive).
bool catalogMatches(CartLine l, {String search = '', String category = ''}) {
  if (category.isNotEmpty && l.category != category) return false;
  final q = search.trim().toLowerCase();
  if (q.isEmpty) return true;
  return l.name.toLowerCase().contains(q) || l.sku.toLowerCase().contains(q);
}
