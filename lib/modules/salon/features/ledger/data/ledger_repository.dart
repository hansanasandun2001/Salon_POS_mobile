import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/ledger/domain/ledger_models.dart';

/// Ledger endpoints (docs/API.md → LEDGER). Income and transactions are
/// read-only in the app (like the web); only expenses can be changed.
class LedgerRepository {
  const LedgerRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/ledger';

  Map<String, dynamic> _q(
    int page,
    int size,
    String search,
    String? from,
    String? to,
  ) => {
    'page': page,
    'page_size': size,
    if (search.isNotEmpty) 'search': search,
    'start_date': ?from,
    'end_date': ?to,
  };

  Future<PageData<IncomeRecord>> income(
    int page,
    int size,
    String search,
    String? from,
    String? to,
  ) async => parsePage(
    await _client.get<dynamic>(
      '$_base/income',
      query: _q(page, size, search, from, to),
    ),
    IncomeRecord.fromJson,
  );

  Future<PageData<ExpenseRecord>> expenses(
    int page,
    int size,
    String search,
    String? from,
    String? to,
  ) async => parsePage(
    await _client.get<dynamic>(
      '$_base/expenses',
      query: _q(page, size, search, from, to),
    ),
    ExpenseRecord.fromJson,
  );

  Future<PageData<TransactionRecord>> transactions(
    int page,
    int size,
    String search,
    String? from,
    String? to,
  ) async => parsePage(
    await _client.get<dynamic>(
      '$_base/transactions',
      query: _q(page, size, search, from, to),
    ),
    TransactionRecord.fromJson,
  );

  /// `kind` = income | expenses | transactions. Uses the `/summary` endpoint.
  Future<LedgerStats> stats(
    String kind,
    List<String> keys,
    String? from,
    String? to,
  ) async {
    final raw = await _client.get<Map<String, dynamic>>(
      '$_base/$kind/summary',
      query: {'start_date': ?from, 'end_date': ?to},
    );
    return LedgerStats.fromJson(raw, keys);
  }

  Future<List<OptionItem>> expenseCategories() async {
    final raw = await _client.get<dynamic>('$_base/expenses/categories');
    return parsePage(raw, OptionItem.fromJson).items;
  }

  Future<void> createExpense(ExpenseInput i) =>
      _client.post<dynamic>('$_base/expenses', data: i.toJson());

  Future<void> updateExpense(String id, ExpenseInput i) =>
      _client.put<dynamic>('$_base/expenses/$id', data: i.toJson());

  Future<void> deleteExpense(String id) =>
      _client.delete<dynamic>('$_base/expenses/$id');
}
