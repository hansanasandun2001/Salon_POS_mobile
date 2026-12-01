import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/shared/catalog_providers.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(ref.watch(apiClientProvider)),
);

/// Active services as cart lines ("Extra Services" tab).
final serviceLinesProvider = FutureProvider.autoDispose<List<CartLine>>((
  ref,
) async {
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
});

/// Active products as cart lines, limited by stock ("Retail Products" tab).
final productLinesProvider = FutureProvider.autoDispose<List<CartLine>>((
  ref,
) async {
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
});

/// Bookings that can still be paid (Approved / In Progress, no invoice).
final openAppointmentsProvider = FutureProvider.autoDispose<List<Appointment>>((
  ref,
) async {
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
});

/// Catalog filter: matches name, SKU or category (case-insensitive).
bool catalogMatches(CartLine l, {String search = '', String category = ''}) {
  if (category.isNotEmpty && l.category != category) return false;
  final q = search.trim().toLowerCase();
  if (q.isEmpty) return true;
  return l.name.toLowerCase().contains(q) || l.sku.toLowerCase().contains(q);
}
