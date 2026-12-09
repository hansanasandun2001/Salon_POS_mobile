import 'package:flutter/material.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/modules/salon/shared/share_catalog_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/utils/text_format.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/filter_chips.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';
import 'package:pos/modules/salon/features/products/presentation/product_form_page.dart';
import 'package:pos/modules/salon/features/products/presentation/products_providers.dart';
import 'package:pos/modules/salon/features/products/presentation/stock_dialogs.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Products page: search, stock filter, list. Staff with only `viewProducts`
/// can look; add / edit / stock needs `manageInventory`.
class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({
    super.key,
    this.initialQuery = '',
    this.lowStockOnly = false,
  });

  /// Deep links: global search (`products?q=`) and the Dashboard low-stock
  /// card (`products?stock=low`).
  final String initialQuery;
  final bool lowStockOnly;

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isEmpty && !widget.lowStockOnly) return;
    Future.microtask(() {
      final n = ref.read(productFiltersProvider.notifier);
      if (widget.initialQuery.isNotEmpty) n.setSearch(widget.initialQuery);
      if (widget.lowStockOnly) n.setStock(2);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(productsProvider);
    final notifier = ref.read(productsProvider.notifier);
    final filters = ref.watch(productFiltersProvider);
    final stats = ref.watch(productStatsProvider).value;
    final canManage = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.inventoryManage);
    final repo = ref.read(productsRepositoryProvider);
    final labels = {
      for (final c in ref.watch(productCategoriesProvider).value ?? const [])
        c.value: c.label,
    };
    String categoryName(String v) => labels[v] ?? titleCase(v);

    Future<void> open([Product? p]) async {
      if (await pushPage<bool>(context, ProductFormPage(product: p)) == true) {
        notifier.refresh();
      }
    }

    Future<void> run(
      Future<void> Function() action, {
      bool deleted = false,
    }) async {
      try {
        await action();
        if (context.mounted) {
          AppSnack.success(context, deleted ? t.commonDeleted : t.commonSaved);
        }
        notifier.refresh();
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> remove(Product p) async {
      if (!requireOnline(context, ref)) return;
      final ok = await confirmDialog(context, message: t.productDeleteMessage);
      if (ok) await run(() => repo.delete(p.id), deleted: true);
    }

    Future<void> stock(Product p, {required bool adjust}) async {
      final changed = adjust
          ? await showAdjustDialog(context, repo, p)
          : await showStockInDialog(context, repo, p);
      if (changed) notifier.refresh();
    }

    Widget status(Product p) {
      if (!p.isActive) {
        return StatusChip(label: t.commonInactive, kind: StatusKind.neutral);
      }
      if (p.outOfStock) {
        return StatusChip(label: t.productOutOfStock, kind: StatusKind.error);
      }
      if (p.lowStock) {
        return StatusChip(label: t.productLowStock, kind: StatusKind.warning);
      }
      return StatusChip(label: t.productInStock, kind: StatusKind.success);
    }

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navProducts),
      floatingActionButton: canManage
          ? OnlineOnlyFab(
              onPressed: open,
              icon: const Icon(Icons.add_rounded),
              label: Text(t.commonAdd),
            )
          : null,
      body: PagedListView(
        value: list,
        onRefresh: () async {
          ref.invalidate(productStatsProvider);
          await notifier.refresh();
        },
        onLoadMore: notifier.loadMore,
        emptyIcon: Icons.inventory_2_outlined,
        emptyTitle: t.productNone,
        emptyMessage: canManage ? t.productNoneMessage : null,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            children: [
              const ShareCatalogButton(kind: 'products'),
              StatStrip(
                boxes: stats == null
                    ? null
                    : [
                        StatBox(t.productStatTotal, '${stats[0]}'),
                        StatBox(t.productStatActive, '${stats[1]}'),
                        StatBox(t.productStatLow, '${stats[2]}'),
                        StatBox(t.productStatOut, '${stats[3]}'),
                      ],
              ),
              const SizedBox(height: AppSpacing.md),
              DebouncedSearch(
                hint: t.productSearch,
                initialValue: widget.initialQuery,
                onChanged: ref.read(productFiltersProvider.notifier).setSearch,
              ),
              const SizedBox(height: AppSpacing.md),
              FilterChips(
                labels: [
                  t.commonAll,
                  t.productInStock,
                  t.productLowStock,
                  t.productOutOfStock,
                ],
                selected: filters.stock,
                onChanged: ref.read(productFiltersProvider.notifier).setStock,
              ),
            ],
          ),
        ),
        itemBuilder: (context, p) => ListRowCard(
          title: p.name,
          subtitle: [
            if (p.sku.isNotEmpty) p.sku,
            if (p.category.isNotEmpty) categoryName(p.category),
            t.productStockUnits('${p.stock}'),
            Money.format(p.sellingPrice),
          ].join(' · '),
          trailing: status(p),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (ctx) => SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: AppTextStyles.section),
                    const SizedBox(height: AppSpacing.sm),
                    status(p),
                    if (p.sku.isNotEmpty)
                      DisplayRow(label: t.productSku, value: p.sku),
                    if (p.category.isNotEmpty)
                      DisplayRow(
                        label: t.commonCategory,
                        value: categoryName(p.category),
                      ),
                    if (p.brand.isNotEmpty)
                      DisplayRow(label: t.productBrand, value: p.brand),
                    DisplayRow(
                      label: t.productSelling,
                      value: Money.format(p.sellingPrice),
                    ),
                    if (canManage)
                      DisplayRow(
                        label: t.productCost,
                        value: Money.format(p.costPrice),
                      ),
                    DisplayRow(label: t.productStock, value: '${p.stock}'),
                    DisplayRow(
                      label: t.productLowLevel,
                      value: '${p.lowStockLevel}',
                    ),
                    if (p.supplier.isNotEmpty)
                      DisplayRow(label: t.productSupplier, value: p.supplier),
                    if (canManage) ...[
                      const Divider(),
                      _Action(
                        ctx,
                        Icons.edit_outlined,
                        t.commonEdit,
                        () => open(p),
                      ),
                      _Action(
                        ctx,
                        Icons.add_box_outlined,
                        t.productStockIn,
                        () => stock(p, adjust: false),
                      ),
                      _Action(
                        ctx,
                        Icons.tune_rounded,
                        t.productAdjust,
                        () => stock(p, adjust: true),
                      ),
                      _Action(
                        ctx,
                        p.isActive
                            ? Icons.toggle_off_outlined
                            : Icons.toggle_on_outlined,
                        p.isActive ? t.commonInactive : t.commonActive,
                        () => run(() => repo.toggle(p.id)),
                      ),
                      _Action(
                        ctx,
                        Icons.delete_outline_rounded,
                        t.commonDelete,
                        () => remove(p),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends ListTile {
  _Action(BuildContext ctx, IconData icon, String label, VoidCallback run)
    : super(
        leading: Icon(icon),
        title: Text(label),
        onTap: () {
          Navigator.pop(ctx);
          run();
        },
      );
}
