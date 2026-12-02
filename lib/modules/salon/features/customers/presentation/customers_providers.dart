import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/customers/data/customers_repository.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/domain/customer_merge.dart';

final customersRepositoryProvider = Provider<CustomersRepository>(
  (ref) => CustomersRepository(ref.watch(apiClientProvider)),
);

/// Search text, gender ('' = all) and sort of the Customers screen.
class CustomerFilters {
  const CustomerFilters({
    this.search = '',
    this.gender = '',
    this.sort = CustomerSort.recent,
  });
  final String search;
  final String gender;
  final CustomerSort sort;

  CustomerFilters copyWith({
    String? search,
    String? gender,
    CustomerSort? sort,
  }) => CustomerFilters(
    search: search ?? this.search,
    gender: gender ?? this.gender,
    sort: sort ?? this.sort,
  );
}

class CustomerFiltersNotifier extends Notifier<CustomerFilters> {
  @override
  CustomerFilters build() => const CustomerFilters();
  void setSearch(String v) => state = state.copyWith(search: v);
  void setGender(String v) => state = state.copyWith(gender: v);
  void setSort(CustomerSort v) => state = state.copyWith(sort: v);
}

final customerFiltersProvider =
    NotifierProvider.autoDispose<CustomerFiltersNotifier, CustomerFilters>(
      CustomerFiltersNotifier.new,
    );

/// Every customer record (pages of 100, at most 500 — the web stops at
/// 100). Needed because duplicates are merged by phone on the phone.
final allCustomersProvider = FutureProvider.autoDispose<List<Customer>>((
  ref,
) async {
  final repo = ref.watch(customersRepositoryProvider);
  final out = <Customer>[];
  for (var p = 1; p <= 5; p++) {
    final d = await repo.list(page: p, pageSize: 100);
    final known = out.map((c) => c.id).toSet();
    final fresh = d.items.where((c) => !known.contains(c.id)).toList();
    out.addAll(fresh);
    final total = d.total;
    if (fresh.isEmpty || d.items.length < 100) break;
    if (total != null && out.length >= total) break;
  }
  return out;
});

/// One row per phone number, filtered + sorted, as a paged state so the
/// shared list view can show it.
final customersProvider =
    Provider.autoDispose<AsyncValue<PagedState<Customer>>>((ref) {
      final f = ref.watch(customerFiltersProvider);
      return ref.watch(mergedCustomersProvider).whenData((all) {
        final rows = sortCustomers([
          for (final c in all)
            if ((f.gender.isEmpty || c.gender == f.gender) &&
                customerMatches(c, f.search))
              c,
        ], f.sort);
        return PagedState(
          items: rows,
          page: 1,
          hasMore: false,
          total: rows.length,
        );
      });
    });

final mergedCustomersProvider =
    Provider.autoDispose<AsyncValue<List<Customer>>>(
      (ref) => ref.watch(allCustomersProvider).whenData(mergeCustomersByPhone),
    );

/// Stat cards from the MERGED list (web B5): customers, visits, revenue,
/// average spend.
final customerStatsProvider = Provider.autoDispose<CustomerStats?>((ref) {
  final all = ref.watch(mergedCustomersProvider).value;
  if (all == null) return null;
  final visits = all.fold<int>(0, (a, c) => a + c.totalVisits);
  final revenue = all.fold<num>(0, (a, c) => a + c.totalSpent);
  return CustomerStats(
    total: all.length,
    visits: visits,
    revenue: revenue,
    avgSpend: all.isEmpty ? 0 : revenue / all.length,
  );
});

/// Visit history of one or more merged records (ids joined by ',').
final customerHistoryProvider = FutureProvider.autoDispose
    .family<List<CustomerVisit>, String>((ref, ids) async {
      final repo = ref.watch(customersRepositoryProvider);
      final parts = ids.split(',').where((e) => e.isNotEmpty).toList();
      final lists = await Future.wait(parts.map(repo.history));
      final all = [for (final l in lists) ...l]
        ..sort((a, b) => b.date.compareTo(a.date));
      return all;
    });
