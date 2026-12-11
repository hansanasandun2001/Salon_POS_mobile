import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/utils/text_format.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/ledger/domain/ledger_models.dart';
import 'package:pos/modules/salon/features/ledger/presentation/expense_form_page.dart';
import 'package:pos/modules/salon/features/ledger/presentation/ledger_providers.dart';
import 'package:pos/modules/salon/features/ledger/presentation/widgets/ledger_header.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Localized name of a payment method (cash / card / bank ...).
String paymentLabel(AppLocalizations t, String method) =>
    switch (method.toLowerCase()) {
      'cash' => t.payCash,
      'card' => t.payCard,
      'bank' || 'bank_transfer' => t.payBank,
      'digital' => t.payDigital,
      _ => method,
    };

/// Income: read-only list (the web has no add/edit either).
class IncomeScreen extends ConsumerWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final n = ref.read(incomeProvider.notifier);
    final s = ref.watch(incomeStatsProvider).value;
    return Scaffold(
      appBar: ShellHeaderBar(title: t.navIncome),
      body: PagedListView(
        value: ref.watch(incomeProvider),
        onRefresh: () async {
          ref.invalidate(incomeStatsProvider);
          await n.refresh();
        },
        onLoadMore: n.loadMore,
        emptyIcon: Icons.trending_up_rounded,
        emptyTitle: t.incomeNone,
        header: LedgerHeader(
          stats: s == null
              ? null
              : [
                  StatBox(t.incomeTotal, Money.format(s.of('totalIncome'))),
                  StatBox(t.incomeService, Money.format(s.of('serviceIncome'))),
                  StatBox(t.incomeProduct, Money.format(s.of('productIncome'))),
                ],
        ),
        itemBuilder: (_, r) => ListRowCard(
          title: r.customerName.isEmpty ? t.navIncome : r.customerName,
          subtitle: [
            r.saleId,
            r.description,
            r.date,
            r.type == 'product' ? t.typeProduct : t.typeService,
            paymentLabel(t, r.paymentMethod),
          ].where((e) => e.isNotEmpty).join(' · '),
          trailing: Text(Money.format(r.amount)),
        ),
      ),
    );
  }
}

/// Transactions: read-only list (payments and refunds).
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final n = ref.read(transactionsProvider.notifier);
    final s = ref.watch(transactionStatsProvider).value;
    return Scaffold(
      appBar: ShellHeaderBar(title: t.navTransactions),
      body: PagedListView(
        value: ref.watch(transactionsProvider),
        onRefresh: () async {
          ref.invalidate(transactionStatsProvider);
          await n.refresh();
        },
        onLoadMore: n.loadMore,
        emptyIcon: Icons.swap_horiz_rounded,
        emptyTitle: t.txNone,
        header: LedgerHeader(
          stats: s == null
              ? null
              : [
                  StatBox(t.txCount, '${s.of('totalTransactions').toInt()}'),
                  StatBox(t.txReceived, Money.format(s.of('totalReceived'))),
                  StatBox(t.txRefunded, Money.format(s.of('totalRefunded'))),
                ],
        ),
        itemBuilder: (_, r) => ListRowCard(
          title: r.customerName.isEmpty ? r.reference : r.customerName,
          subtitle: [
            r.date,
            r.isRefund ? t.txRefund : t.txPayment,
            paymentLabel(t, r.paymentMethod),
          ].where((e) => e.isNotEmpty).join(' · '),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${r.isRefund ? '-' : ''}${Money.format(r.amount)}'),
              StatusChip(
                label: r.ok ? t.txSuccessful : t.txFailed,
                kind: r.ok ? StatusKind.success : StatusKind.error,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Expenses: list + add / edit / delete.
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final n = ref.read(expensesProvider.notifier);
    final s = ref.watch(expenseStatsProvider).value;

    void reload() {
      ref.invalidate(expenseStatsProvider);
      n.refresh();
    }

    Future<void> open([ExpenseRecord? e]) async {
      if (await pushPage<bool>(context, ExpenseFormPage(expense: e)) == true) {
        reload();
      }
    }

    Future<void> remove(ExpenseRecord e) async {
      if (!requireOnline(context, ref)) return;
      final ok = await confirmDialog(context, message: t.expenseDeleteMessage);
      if (!ok) return;
      try {
        await ref.read(ledgerRepositoryProvider).deleteExpense(e.id);
        if (context.mounted) AppSnack.success(context, t.commonDeleted);
        reload();
      } catch (err) {
        if (context.mounted) AppSnack.error(context, err);
      }
    }

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navExpenses),
      floatingActionButton: OnlineOnlyFab(
        onPressed: open,
        icon: const Icon(Icons.add_rounded),
        label: Text(t.commonAdd),
      ),
      body: PagedListView(
        value: ref.watch(expensesProvider),
        onRefresh: () async => reload(),
        onLoadMore: n.loadMore,
        emptyIcon: Icons.trending_down_rounded,
        emptyTitle: t.expenseNone,
        emptyMessage: t.expenseNoneMessage,
        header: LedgerHeader(
          stats: s == null
              ? null
              : [
                  StatBox(t.expenseTotal, Money.format(s.of('totalExpenses'))),
                  StatBox(t.expenseThisMonth, Money.format(s.of('thisMonth'))),
                  StatBox(
                    t.expenseCategoryCount,
                    '${s.of('expenseCategoriesCount').toInt()}',
                  ),
                ],
        ),
        itemBuilder: (_, e) => ListRowCard(
          title: e.title,
          subtitle: [
            e.date,
            titleCase(e.category),
            paymentLabel(t, e.paymentMethod),
          ].where((x) => x.isNotEmpty).join(' · '),
          trailing: Text(Money.format(e.amount)),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(t.commonEdit),
                    onTap: () {
                      Navigator.pop(ctx);
                      open(e);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded),
                    title: Text(t.commonDelete),
                    onTap: () {
                      Navigator.pop(ctx);
                      remove(e);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
