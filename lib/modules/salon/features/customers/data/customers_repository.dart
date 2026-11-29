import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';

/// Customers endpoints (docs/API.md → CUSTOMERS). Screens reach this only
/// through providers.
class CustomersRepository {
  const CustomersRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/customers';

  Future<PageData<Customer>> list({
    required int page,
    required int pageSize,
    String search = '',
  }) async {
    final raw = await _client.get<dynamic>(
      _base,
      query: {
        'page': page,
        'page_size': pageSize,
        if (search.isNotEmpty) 'search': search,
      },
    );
    return parsePage(raw, Customer.fromJson);
  }

  Future<CustomerStats> stats() async => CustomerStats.fromJson(
    await _client.get<Map<String, dynamic>>('$_base/stats'),
  );

  Future<List<CustomerVisit>> history(String id) async {
    final raw = await _client.get<dynamic>('$_base/$id/history');
    return parsePage(raw, CustomerVisit.fromJson).items;
  }

  Future<void> create(CustomerInput input) =>
      _client.post<dynamic>(_base, data: input.toJson());

  Future<void> update(String id, CustomerInput input) =>
      _client.put<dynamic>('$_base/$id', data: input.toJson());

  Future<void> delete(String id) => _client.delete<dynamic>('$_base/$id');
}
