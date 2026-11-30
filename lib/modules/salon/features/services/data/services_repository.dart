import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';

/// Services endpoints (docs/API.md → SERVICES).
class ServicesRepository {
  const ServicesRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/services';

  /// [active]: null = all, true = active only, false = inactive only.
  Future<PageData<ServiceItem>> list({
    required int page,
    required int pageSize,
    String search = '',
    bool? active,
  }) async {
    final raw = await _client.get<dynamic>(
      _base,
      query: {
        'page': page,
        'page_size': pageSize,
        if (search.isNotEmpty) 'search': search,
        'is_active': ?active,
      },
    );
    return parsePage(raw, ServiceItem.fromJson);
  }

  /// `{totalServices, categoriesCount, activeServices, inactiveServices}`.
  Future<Map<String, dynamic>> stats() =>
      _client.get<Map<String, dynamic>>('$_base/stats');

  Future<List<OptionItem>> categories() async {
    final raw = await _client.get<dynamic>('$_base/categories');
    return parsePage(raw, OptionItem.fromJson).items;
  }

  Future<void> create(ServiceInput input) =>
      _client.post<dynamic>(_base, data: input.toJson());

  Future<void> update(String id, ServiceInput input) =>
      _client.put<dynamic>('$_base/$id', data: input.toJson());

  Future<void> delete(String id) => _client.delete<dynamic>('$_base/$id');

  Future<void> toggle(String id) =>
      _client.patch<dynamic>('$_base/$id/toggle-status');
}
