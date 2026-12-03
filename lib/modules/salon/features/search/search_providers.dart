import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/domain/customer_merge.dart';
import 'package:pos/modules/salon/features/customers/presentation/customers_providers.dart';
import 'package:pos/modules/salon/features/orders/presentation/orders_providers.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';
import 'package:pos/modules/salon/features/products/presentation/products_providers.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';
import 'package:pos/modules/salon/features/services/presentation/services_providers.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

/// Top N hits per group (web global search).
const _top = 5;

bool _has(String v, String q) => v.toLowerCase().contains(q);

/// Phone match on the normalized Sri Lankan key, only for phone-like queries
/// (see [Phone.isPhoneQuery]): "ORD-001" never matches a phone with "001".
bool _phoneHit(String phone, String q) {
  if (!Phone.isPhoneQuery(q)) return false;
  final d = Phone.digits(q);
  final key = Phone.normalizePhoneKey(phone);
  return key.contains(d) || key.contains(Phone.normalizePhoneKey(d));
}

/// Pure matchers (unit tested).
bool appointmentHit(Appointment a, String q) =>
    _has(a.number, q) ||
    _has(a.customerName, q) ||
    _has(a.staffName, q) ||
    a.services.any((s) => _has(s.name, q)) ||
    _phoneHit(a.customerPhone, q);

bool productHit(Product p, String q) =>
    _has(p.name, q) || _has(p.sku, q) || _has(p.brand, q);

bool serviceHit(ServiceItem s, String q) =>
    _has(s.name, q) || _has(s.category, q);

/// The result groups, in screen order.
enum SearchGroup { appointments, customers, orders, products, services }

/// How long a loaded list is reused while the user keeps typing.
const searchCacheFor = Duration(seconds: 60);

/// Keeps a successful list for [searchCacheFor]; a failure is not cached.
FutureProvider<List<T>> _cachedList<T>(
  Future<List<T>> Function(Ref ref) load,
) => FutureProvider.autoDispose<List<T>>((ref) async {
  final items = await load(ref);
  final link = ref.keepAlive();
  final timer = Timer(searchCacheFor, link.close);
  ref.onDispose(timer.cancel);
  return items;
});

// Full lists (first 100, like the web), loaded once and filtered on the
// phone for every query. The live server takes ~25 s for these.
final _appointmentsList = _cachedList<Appointment>(
  (ref) async =>
      (await ref
              .read(appointmentsRepositoryProvider)
              .list(page: 1, pageSize: 100))
          .items,
);
final _customersList = _cachedList<Customer>(
  (ref) async => mergeCustomersByPhone(
    (await ref.read(customersRepositoryProvider).list(page: 1, pageSize: 100))
        .items,
  ),
);
final _productsList = _cachedList<Product>(
  (ref) async =>
      (await ref.read(productsRepositoryProvider).list(page: 1, pageSize: 100))
          .items,
);
final _servicesList = _cachedList<ServiceItem>(
  (ref) async =>
      (await ref.read(servicesRepositoryProvider).list(page: 1, pageSize: 100))
          .items,
);

/// Is [group] allowed for this user (permission + plan)?
final searchGroupAllowedProvider = Provider.autoDispose
    .family<bool, SearchGroup>((ref, g) {
      final perms = ref.watch(permissionsProvider);
      bool plan(PlanFeature f) => ref.watch(planAllowsProvider(f));
      return switch (g) {
        SearchGroup.appointments =>
          perms.can(SalonPermissions.appointmentsView) &&
              plan(PlanFeature.appointments),
        SearchGroup.customers =>
          perms.can(SalonPermissions.customersView) &&
              plan(PlanFeature.customers),
        SearchGroup.orders =>
          perms.can(SalonPermissions.productsView) &&
              plan(PlanFeature.webOrders),
        SearchGroup.products =>
          perms.can(SalonPermissions.productsView) &&
              plan(PlanFeature.products),
        SearchGroup.services =>
          perms.can(SalonPermissions.servicesManage) &&
              plan(PlanFeature.services),
      };
    });

/// Top 5 hits of one group for a query (from 2 characters). Each group is its
/// own provider, so the screen shows every group as soon as it arrives and
/// one slow or failing group never hides the others. Not allowed -> empty.
final searchGroupProvider = FutureProvider.autoDispose
    .family<List<Object>, (SearchGroup, String)>((ref, key) async {
      final (group, raw) = key;
      final q = raw.trim().toLowerCase();
      if (q.length < 2 || !ref.watch(searchGroupAllowedProvider(group))) {
        return const [];
      }
      List<Object> top<T extends Object>(List<T> all, bool Function(T) hit) =>
          all.where(hit).take(_top).toList();
      return switch (group) {
        SearchGroup.appointments => top(
          await ref.watch(_appointmentsList.future),
          (a) => appointmentHit(a, q),
        ),
        SearchGroup.customers => top(
          await ref.watch(_customersList.future),
          (c) => customerMatches(c, q),
        ),
        // Orders are searched on the server (number / phone / name).
        SearchGroup.orders =>
          (await ref
                  .read(ordersRepositoryProvider)
                  .list(page: 1, pageSize: _top, search: raw.trim()))
              .items,
        SearchGroup.products => top(
          await ref.watch(_productsList.future),
          (p) => productHit(p, q),
        ),
        SearchGroup.services => top(
          await ref.watch(_servicesList.future),
          (s) => serviceHit(s, q),
        ),
      };
    });
