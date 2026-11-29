import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/ledger/data/ledger_repository.dart';
import 'package:pos/modules/salon/features/ledger/domain/ledger_models.dart';

final ledgerRepositoryProvider = Provider<LedgerRepository>(
  (ref) => LedgerRepository(ref.watch(apiClientProvider)),
);

/// Search text and an optional date range (`YYYY-MM-DD`). Reset when the
/// user leaves the ledger screens (autoDispose).
class LedgerFilters {
  const LedgerFilters({this.search = '', this.from, this.to});
  final String search;
  final String? from;
  final String? to;

  LedgerFilters copyWith({String? search, String? from, String? to}) =>
      LedgerFilters(
        search: search ?? this.search,
        from: from ?? this.from,
        to: to ?? this.to,
      );
}

class LedgerFiltersNotifier extends Notifier<LedgerFilters> {
  @override
  LedgerFilters build() => const LedgerFilters();
  void setSearch(String v) => state = state.copyWith(search: v);
  void setRange(String? from, String? to) =>
      state = LedgerFilters(search: state.search, from: from, to: to);
}

final ledgerFiltersProvider =
    NotifierProvider.autoDispose<LedgerFiltersNotifier, LedgerFilters>(
      LedgerFiltersNotifier.new,
    );

class IncomeNotifier extends PagedNotifier<IncomeRecord> {
  @override
  Future<PagedState<IncomeRecord>> build() {
    ref.watch(ledgerFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<IncomeRecord>> fetch(int page) {
    final f = ref.read(ledgerFiltersProvider);
    return ref
        .read(ledgerRepositoryProvider)
        .income(page, pageSize, f.search, f.from, f.to);
  }

  @override
  String idOf(IncomeRecord item) => item.id;
}

class ExpensesNotifier extends PagedNotifier<ExpenseRecord> {
  @override
  Future<PagedState<ExpenseRecord>> build() {
    ref.watch(ledgerFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<ExpenseRecord>> fetch(int page) {
    final f = ref.read(ledgerFiltersProvider);
    return ref
        .read(ledgerRepositoryProvider)
        .expenses(page, pageSize, f.search, f.from, f.to);
  }

  @override
  String idOf(ExpenseRecord item) => item.id;
}

class TransactionsNotifier extends PagedNotifier<TransactionRecord> {
  @override
  Future<PagedState<TransactionRecord>> build() {
    ref.watch(ledgerFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<TransactionRecord>> fetch(int page) {
    final f = ref.read(ledgerFiltersProvider);
    return ref
        .read(ledgerRepositoryProvider)
        .transactions(page, pageSize, f.search, f.from, f.to);
  }

  @override
  String idOf(TransactionRecord item) => item.id;
}

final incomeProvider =
    AsyncNotifierProvider.autoDispose<IncomeNotifier, PagedState<IncomeRecord>>(
      IncomeNotifier.new,
    );

final expensesProvider =
    AsyncNotifierProvider.autoDispose<
      ExpensesNotifier,
      PagedState<ExpenseRecord>
    >(ExpensesNotifier.new);

final transactionsProvider =
    AsyncNotifierProvider.autoDispose<
      TransactionsNotifier,
      PagedState<TransactionRecord>
    >(TransactionsNotifier.new);

/// Stat boxes: key = income | expenses | transactions.
final incomeStatsProvider = FutureProvider.autoDispose<LedgerStats>((ref) {
  final f = ref.watch(ledgerFiltersProvider);
  return ref
      .watch(ledgerRepositoryProvider)
      .stats(
        'income',
        ['totalIncome', 'serviceIncome', 'productIncome'],
        f.from,
        f.to,
      );
});

final expenseStatsProvider = FutureProvider.autoDispose<LedgerStats>((ref) {
  final f = ref.watch(ledgerFiltersProvider);
  return ref
      .watch(ledgerRepositoryProvider)
      .stats(
        'expenses',
        ['totalExpenses', 'thisMonth', 'expenseCategoriesCount'],
        f.from,
        f.to,
      );
});

final transactionStatsProvider = FutureProvider.autoDispose<LedgerStats>((ref) {
  final f = ref.watch(ledgerFiltersProvider);
  return ref
      .watch(ledgerRepositoryProvider)
      .stats(
        'transactions',
        ['totalTransactions', 'totalReceived', 'totalRefunded'],
        f.from,
        f.to,
      );
});

final expenseCategoriesProvider = FutureProvider.autoDispose<List<OptionItem>>(
  (ref) => ref.watch(ledgerRepositoryProvider).expenseCategories(),
);
