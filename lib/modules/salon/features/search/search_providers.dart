import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/domain/customer_merge.dart';
import 'package:pos/modules/salon/features/customers/presentation/customers_providers.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';
import 'package:pos/modules/salon/features/orders/presentation/orders_providers.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';
import 'package:pos/modules/salon/features/products/presentation/products_providers.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';
import 'package:pos/modules/salon/features/services/presentation/services_providers.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

/// Results of the header search (web global search): top 5 per group.
/// `null` group = not allowed (permission / plan) or failed to load.
class GlobalSearchResults {
  const GlobalSearchResults({
    this.appointments,
    this.customers,
    this.orders,
    this.products,
    this.services,
  });
  final List<Appointment>? appointments;
  final List<Customer>? customers;
  final List<WebOrder>? orders;
  final List<Product>? products;
  final List<ServiceItem>? services;

  bool get isEmpty => [
    appointments,
    customers,
    orders,
    products,
    services,
  ].every((l) => l == null || l.isEmpty);
}

const _top = 5;

bool _has(String v, String q) => v.toLowerCase().contains(q);

/// Phone match on the normalized Sri Lankan key (from 3 digits).
bool _phoneHit(String phone, String q) {
  final d = Phone.digits(q);
  if (d.length < 3) return false;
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

/// From 2 characters. Each group runs on its own; one failing group never
/// hides the others.
final globalSearchProvider = FutureProvider.autoDispose
    .family<GlobalSearchResults, String>((ref, raw) async {
      final q = raw.trim().toLowerCase();
      if (q.length < 2) return const GlobalSearchResults();
      final perms = ref.watch(permissionsProvider);
      bool plan(PlanFeature f) => ref.watch(planAllowsProvider(f));

      Future<List<T>?> safe<T>(
        bool allowed,
        Future<List<T>> Function() job,
      ) async {
        if (!allowed) return null;
        try {
          return await job();
        } catch (_) {
          return null;
        }
      }

      final r = await Future.wait<List<Object>?>([
        safe(
          perms.can(SalonPermissions.appointmentsView) &&
              plan(PlanFeature.appointments),
          () async =>
              (await ref
                      .read(appointmentsRepositoryProvider)
                      .list(page: 1, pageSize: 100))
                  .items
                  .where((a) => appointmentHit(a, q))
                  .take(_top)
                  .toList(),
        ),
        safe(
          perms.can(SalonPermissions.customersView) &&
              plan(PlanFeature.customers),
          () async => mergeCustomersByPhone(
            (await ref
                    .read(customersRepositoryProvider)
                    .list(page: 1, pageSize: 100))
                .items,
          ).where((c) => customerMatches(c, q)).take(_top).toList(),
        ),
        safe(
          perms.can(SalonPermissions.productsView) &&
              plan(PlanFeature.webOrders),
          () async =>
              (await ref
                      .read(ordersRepositoryProvider)
                      .list(page: 1, pageSize: _top, search: raw.trim()))
                  .items,
        ),
        safe(
          perms.can(SalonPermissions.productsView) &&
              plan(PlanFeature.products),
          () async =>
              (await ref
                      .read(productsRepositoryProvider)
                      .list(page: 1, pageSize: 100))
                  .items
                  .where((p) => productHit(p, q))
                  .take(_top)
                  .toList(),
        ),
        safe(
          perms.can(SalonPermissions.servicesManage) &&
              plan(PlanFeature.services),
          () async =>
              (await ref
                      .read(servicesRepositoryProvider)
                      .list(page: 1, pageSize: 100))
                  .items
                  .where((s) => serviceHit(s, q))
                  .take(_top)
                  .toList(),
        ),
      ]);
      return GlobalSearchResults(
        appointments: r[0]?.cast<Appointment>(),
        customers: r[1]?.cast<Customer>(),
        orders: r[2]?.cast<WebOrder>(),
        products: r[3]?.cast<Product>(),
        services: r[4]?.cast<ServiceItem>(),
      );
    });
