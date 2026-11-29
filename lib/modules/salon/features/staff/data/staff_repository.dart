import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/staff/domain/staff_member.dart';

/// Staff endpoints (docs/API.md → STAFF).
class StaffRepository {
  const StaffRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/staff';

  Future<PageData<StaffMember>> list({
    required int page,
    required int pageSize,
    String search = '',
    String? status,
  }) async {
    final raw = await _client.get<dynamic>(
      _base,
      query: {
        'page': page,
        'page_size': pageSize,
        if (search.isNotEmpty) 'search': search,
        'status': ?status,
      },
    );
    return parsePage(raw, StaffMember.fromJson);
  }

  Future<List<OptionItem>> roles() async {
    final raw = await _client.get<dynamic>('$_base/roles');
    return parsePage(raw, OptionItem.fromJson).items;
  }

  Future<void> create(StaffInput input) =>
      _client.post<dynamic>(_base, data: input.toJson());

  Future<void> update(String id, StaffInput input) =>
      _client.put<dynamic>('$_base/$id', data: input.toJson());

  Future<void> delete(String id) => _client.delete<dynamic>('$_base/$id');

  Future<void> toggle(String id) =>
      _client.patch<dynamic>('$_base/$id/toggle-status');
}
