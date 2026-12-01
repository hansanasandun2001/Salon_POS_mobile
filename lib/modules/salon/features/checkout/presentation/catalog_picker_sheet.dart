import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/shared/catalog_providers.dart';

/// Bottom sheet that lists active services or products; tapping a row returns
/// it as a [CartLine] (quantity 1). Products out of stock are disabled.
Future<CartLine?> pickCartLine(
  BuildContext context, {
  required bool products,
}) => showModalBottomSheet<CartLine>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.7,
    child: _Sheet(products: products),
  ),
);

/// Services as cart lines.
final serviceLinesProvider = FutureProvider.autoDispose<List<CartLine>>((
  ref,
) async {
  final items = await ref.watch(activeServicesProvider.future);
  return [
    for (final s in items)
      CartLine(
        id: s.id,
        name: s.name,
        unitPrice: s.price,
        isProduct: false,
        category: s.category,
      ),
  ];
});

/// Products as cart lines (limited by stock).
final productLinesProvider = FutureProvider.autoDispose<List<CartLine>>((
  ref,
) async {
  final items = await ref.watch(sellableProductsProvider.future);
  return [
    for (final p in items)
      CartLine(
        id: p.id,
        name: p.name,
        unitPrice: p.sellingPrice,
        isProduct: true,
        maxQuantity: p.stock,
        category: p.category,
      ),
  ];
});

class _Sheet extends ConsumerWidget {
  const _Sheet({required this.products});

  final bool products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final provider = products ? productLinesProvider : serviceLinesProvider;
    return ref
        .watch(provider)
        .when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: errorText(context, e),
            retryLabel: t.retry,
            onRetry: () => ref.invalidate(provider),
          ),
          data: (lines) {
            if (lines.isEmpty) return Center(child: Text(t.coPickEmpty));
            return ListView.builder(
              itemCount: lines.length,
              itemBuilder: (_, i) {
                final l = lines[i];
                final out = l.maxQuantity != null && l.maxQuantity! <= 0;
                return ListTile(
                  enabled: !out,
                  title: Text(l.name),
                  subtitle: l.maxQuantity == null
                      ? null
                      : Text(
                          out
                              ? t.coOutOfStock
                              : t.productStockUnits('${l.maxQuantity}'),
                        ),
                  trailing: Text(Money.format(l.unitPrice)),
                  onTap: out ? null : () => Navigator.pop(context, l),
                );
              },
            );
          },
        );
  }
}
