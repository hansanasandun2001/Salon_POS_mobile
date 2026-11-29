import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';
import 'package:pos/modules/salon/features/products/presentation/products_providers.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';
import 'package:pos/modules/salon/features/services/presentation/services_providers.dart';
import 'package:pos/modules/salon/features/staff/domain/staff_member.dart';
import 'package:pos/modules/salon/features/staff/presentation/staff_providers.dart';

/// Short lists (first 100, active only) used by pickers in Appointments and
/// POS Terminal. Same limit as the web (docs/WEB_REFERENCE.md §3.2).
/// If the user may not read a list the backend answers 403: the picker shows
/// the error text and the rest of the form still works.
final activeServicesProvider = FutureProvider.autoDispose<List<ServiceItem>>(
  (ref) async =>
      (await ref
              .watch(servicesRepositoryProvider)
              .list(page: 1, pageSize: 100, active: true))
          .items,
);

final activeStaffProvider = FutureProvider.autoDispose<List<StaffMember>>(
  (ref) async =>
      (await ref
              .watch(staffRepositoryProvider)
              .list(page: 1, pageSize: 100, status: 'active'))
          .items,
);

final sellableProductsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) async =>
      (await ref.watch(productsRepositoryProvider).list(page: 1, pageSize: 100))
          .items
          .where((p) => p.isActive)
          .toList(),
);
