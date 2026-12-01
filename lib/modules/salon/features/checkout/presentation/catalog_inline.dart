import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_item_card.dart';

/// Catalog explorer of the web POS: "Retail Products (n)" / "Extra Services
/// (n)" tabs, search (name or SKU), category chips and item cards.
/// It is part of the page's single scroll view (no nested scrolling): it
/// shows [_pageSize] items and a "Show more" button.
class CatalogInline extends ConsumerStatefulWidget {
  const CatalogInline({
    super.key,
    required this.onAdd,
    this.enabled = true,
    this.inCart = const {},
  });

  final ValueChanged<CartLine> onAdd;
  final bool enabled;

  /// `p:<id>` / `s:<id>` → quantity in the cart (badge on the card).
  final Map<String, int> inCart;

  @override
  ConsumerState<CatalogInline> createState() => _CatalogInlineState();
}

class _CatalogInlineState extends ConsumerState<CatalogInline> {
  static const _pageSize = 20;

  bool _products = true; // web opens on Retail Products
  String _search = '';
  String _category = '';
  int _shown = _pageSize;

  void _setTab(bool products) => setState(() {
    _products = products;
    _search = '';
    _category = '';
    _shown = _pageSize;
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final products = ref.watch(productLinesProvider);
    final services = ref.watch(serviceLinesProvider);
    final provider = _products ? productLinesProvider : serviceLinesProvider;
    final async = _products ? products : services;
    String tab(String label, AsyncValue<List<CartLine>> a) =>
        a.hasValue ? '$label (${a.value!.length})' : label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: true,
              label: Text(tab(t.coTabProducts, products), maxLines: 2),
            ),
            ButtonSegment(
              value: false,
              label: Text(tab(t.coTabServices, services), maxLines: 2),
            ),
          ],
          selected: {_products},
          onSelectionChanged: (s) => _setTab(s.first),
        ),
        const SizedBox(height: AppSpacing.sm),
        DebouncedSearch(
          key: ValueKey(_products),
          hint: _products ? t.coSearchProducts : t.coSearchServices,
          onChanged: (v) => setState(() {
            _search = v;
            _shown = _pageSize;
          }),
        ),
        _chips(t, async.value),
        const SizedBox(height: AppSpacing.sm),
        async.when(
          skipLoadingOnRefresh: false,
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => ErrorView(
            message: errorText(context, e),
            retryLabel: t.retry,
            onRetry: () => ref.invalidate(provider),
          ),
          data: (all) => _list(t, all),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations t, List<CartLine> all) {
    final lines = all
        .where((l) => catalogMatches(l, search: _search, category: _category))
        .toList();
    if (lines.isEmpty) {
      final text = _search.isNotEmpty
          ? (_products
                ? t.coNoProductsMatch(_search)
                : t.coNoServicesMatch(_search))
          : (_products ? t.coNoProductsInCategory : t.coPickEmpty);
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        ),
      );
    }
    final visible = lines.take(_shown).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PosItemCard(
              line: l,
              inCart: widget.inCart['${l.isProduct ? 'p' : 's'}:${l.id}'] ?? 0,
              onAdd: widget.enabled
                  ? () {
                      widget.onAdd(l);
                      AppSnack.success(context, t.coAdded(l.name));
                    }
                  : null,
            ),
          ),
        if (lines.length > visible.length)
          TextButton(
            onPressed: () => setState(() => _shown += _pageSize),
            child: Text('${t.coShowMore} (${lines.length - visible.length})'),
          ),
      ],
    );
  }

  /// "All" + one chip per category of the loaded list.
  Widget _chips(AppLocalizations t, List<CartLine>? all) {
    final cats = <String>{
      for (final l in all ?? const <CartLine>[])
        if (l.category.isNotEmpty) l.category,
    }.toList()..sort();
    if (cats.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final c in ['', ...cats])
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: Text(c.isEmpty ? t.coCategoryAll : c),
                  selected: _category == c,
                  onSelected: (_) => setState(() {
                    _category = c;
                    _shown = _pageSize;
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
