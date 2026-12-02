import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/filter_chips.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/open_receipt.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';
import 'package:pos/modules/salon/features/orders/presentation/orders_providers.dart';
import 'package:pos/modules/salon/features/orders/presentation/widgets/web_order_card.dart';
import 'package:pos/modules/salon/features/orders/presentation/widgets/web_order_sheet.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// "Web Orders" (web pages/orders): product orders from the Share Web store.
/// [initialQuery] / [viewId] come from global search deep links.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.initialQuery = '', this.viewId});

  final String initialQuery;
  final String? viewId;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  final _busy = <String>{};
  bool _openedView = false;

  static const _filters = <WebOrderStatus?>[
    null,
    WebOrderStatus.pending,
    WebOrderStatus.ready,
    WebOrderStatus.completed,
    WebOrderStatus.cancelled,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isNotEmpty) {
      Future.microtask(
        () => ref.read(orderSearchProvider.notifier).set(widget.initialQuery),
      );
    }
  }

  void _reload() {
    ref.invalidate(orderStatsProvider);
    ref.read(ordersProvider.notifier).refresh();
  }

  Future<void> _setStatus(WebOrder o, WebOrderStatus s) async {
    final t = AppLocalizations.of(context);
    setState(() => _busy.add(o.id));
    try {
      final msg = await ref.read(ordersProvider.notifier).setStatus(o, s);
      if (!mounted) return;
      final (label, _) = webOrderStatusUi(t, s);
      AppSnack.success(
        context,
        msg.isNotEmpty ? msg : t.orderMarkedAs(o.number, label),
      );
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(o.id));
    }
  }

  Future<void> _cancel(WebOrder o) async {
    final t = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: t.orderCancelTitle(o.number),
      message: t.orderCancelMessage,
      confirmLabel: t.orderCancel,
    );
    if (ok && mounted) await _setStatus(o, WebOrderStatus.cancelled);
  }

  Future<void> _checkout(WebOrder o) async {
    final done = await pushPage<bool>(context, CheckoutPage(webOrder: o));
    if (done == true && mounted) _reload();
  }

  Future<void> _view(WebOrder o, bool canAct) async {
    final a = await showWebOrderSheet(context, o, canAct: canAct);
    if (!mounted || a == null) return;
    switch (a) {
      case WebOrderAction.ready:
        await _setStatus(o, WebOrderStatus.ready);
      case WebOrderAction.checkout:
        await _checkout(o);
      case WebOrderAction.cancel:
        await _cancel(o);
      case WebOrderAction.print:
        await openInvoiceReceipt(context, ref, o.invoiceId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(ordersProvider);
    final notifier = ref.read(ordersProvider.notifier);
    final stats = ref.watch(orderStatsProvider).value;
    final status = ref.watch(orderStatusFilterProvider);
    final canAct = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.checkoutCreate);

    // Deep link from global search: open the order once it is loaded.
    final viewId = widget.viewId;
    if (!_openedView && viewId != null) {
      final found = list.value?.items.where((o) => o.id == viewId).firstOrNull;
      if (found != null) {
        _openedView = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _view(found, canAct);
        });
      }
    }

    String filterLabel(WebOrderStatus? s) =>
        s == null ? t.orderAll : webOrderStatusUi(t, s).$1;

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navWebOrders),
      body: PagedListView(
        value: list,
        onRefresh: () async => _reload(),
        onLoadMore: notifier.loadMore,
        emptyIcon: Icons.shopping_bag_outlined,
        emptyTitle: t.orderNone,
        emptyMessage: t.orderNoneMessage,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatStrip(
                boxes: stats == null
                    ? null
                    : [
                        StatBox(t.orderStatTotal, '${stats.total}'),
                        StatBox(t.orderPending, '${stats.pending}'),
                        StatBox(t.orderReady, '${stats.ready}'),
                        StatBox(t.orderCompleted, '${stats.completed}'),
                      ],
              ),
              const SizedBox(height: AppSpacing.md),
              DebouncedSearch(
                hint: t.orderSearch,
                initialValue: widget.initialQuery,
                onChanged: (v) => ref.read(orderSearchProvider.notifier).set(v),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilterChips(
                labels: [for (final s in _filters) filterLabel(s)],
                selected: _filters.indexOf(status),
                onChanged: (i) => ref
                    .read(orderStatusFilterProvider.notifier)
                    .set(_filters[i]),
              ),
            ],
          ),
        ),
        itemBuilder: (context, o) => WebOrderCard(
          order: o,
          busy: _busy.contains(o.id),
          onView: () => _view(o, canAct),
          onReady: canAct ? () => _setStatus(o, WebOrderStatus.ready) : null,
          onCheckout: canAct ? () => _checkout(o) : null,
          onPrint: () => openInvoiceReceipt(context, ref, o.invoiceId!),
        ),
      ),
    );
  }
}
