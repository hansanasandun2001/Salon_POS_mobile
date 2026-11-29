import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/customers/data/customers_repository.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';

final customersRepositoryProvider = Provider<CustomersRepository>(
  (ref) => CustomersRepository(ref.watch(apiClientProvider)),
);

class CustomerSearch extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

final customerSearchProvider = NotifierProvider<CustomerSearch, String>(
  CustomerSearch.new,
);

class CustomersNotifier extends PagedNotifier<Customer> {
  @override
  Future<PagedState<Customer>> build() {
    ref.watch(customerSearchProvider);
    return super.build();
  }

  @override
  Future<PageData<Customer>> fetch(int page) => ref
      .read(customersRepositoryProvider)
      .list(
        page: page,
        pageSize: pageSize,
        search: ref.read(customerSearchProvider),
      );

  @override
  String idOf(Customer item) => item.id;
}

final customersProvider =
    AsyncNotifierProvider.autoDispose<CustomersNotifier, PagedState<Customer>>(
      CustomersNotifier.new,
    );

final customerStatsProvider = FutureProvider.autoDispose<CustomerStats>(
  (ref) => ref.watch(customersRepositoryProvider).stats(),
);

final customerHistoryProvider = FutureProvider.autoDispose
    .family<List<CustomerVisit>, String>(
      (ref, id) => ref.watch(customersRepositoryProvider).history(id),
    );
