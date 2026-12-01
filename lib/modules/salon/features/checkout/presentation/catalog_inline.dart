import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/catalog_picker_sheet.dart';

/// Like the web POS: Products / Services tabs, a search box and a list where
/// each row has an Add button. Replaces the two "Add ..." buttons + sheet.
class CatalogInline extends ConsumerStatefulWidget {
  const CatalogInline({super.key, required this.onAdd, this.enabled = true});

  final ValueChanged<CartLine> onAdd;
  final bool enabled;

  @override
  ConsumerState<CatalogInline> createState() => _CatalogInlineState();
}

class _CatalogInlineState extends ConsumerState<CatalogInline> {
  /// "All" + one chip per category found in the loaded list.
  Widget _categoryChips(AppLocalizations t, List<CartLine>? all) {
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
                  onSelected: (_) => setState(() => _category = c),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _products = false;
  String _search = '';
  String _category = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final provider = _products ? productLinesProvider : serviceLinesProvider;
    final async = ref.watch(provider);
    final count = async.value?.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: true,
              label: Text(
                count != null && _products
                    ? '${t.coTabProducts} ($count)'
                    : t.coTabProducts,
              ),
            ),
            ButtonSegment(
              value: false,
              label: Text(
                count != null && !_products
                    ? '${t.coTabServices} ($count)'
                    : t.coTabServices,
              ),
            ),
          ],
          selected: {_products},
          onSelectionChanged: (s) => setState(() {
            _products = s.first;
            _search = '';
            _category = '';
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        DebouncedSearch(
          key: ValueKey(_products),
          hint: t.coSearchCatalog,
          onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
        ),
        _categoryChips(t, async.value),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 300,
          child: async.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: errorText(context, e),
              retryLabel: t.retry,
              onRetry: () => ref.invalidate(provider),
            ),
            data: (all) {
              final lines = all
                  .where(
                    (l) =>
                        (_category.isEmpty || l.category == _category) &&
                        (_search.isEmpty ||
                            l.name.toLowerCase().contains(_search)),
                  )
                  .toList();
              if (lines.isEmpty) return Center(child: Text(t.coPickEmpty));
              return ListView.separated(
                itemCount: lines.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final l = lines[i];
                  final out = l.maxQuantity != null && l.maxQuantity! <= 0;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.name),
                    subtitle: Text(
                      [
                        Money.format(l.unitPrice),
                        if (l.maxQuantity != null)
                          out
                              ? t.coOutOfStock
                              : t.productStockUnits('${l.maxQuantity}'),
                      ].join(' · '),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: out ? AppColors.error : AppColors.inkMuted,
                      ),
                    ),
                    trailing: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: out || !widget.enabled
                          ? null
                          : () {
                              widget.onAdd(l);
                              AppSnack.success(context, '+ ${l.name}');
                            },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(t.commonAdd),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
