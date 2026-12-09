import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/products/data/products_repository.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';

/// "Stock in" dialog: asks a quantity (>= 1), calls the API, returns true
/// when the stock changed.
Future<bool> showStockInDialog(
  BuildContext context,
  ProductsRepository repo,
  Product p,
) => _stockDialog(context, p, adjust: false, repo: repo);

/// "Adjust stock": damaged / lost / correction + quantity + reason.
Future<bool> showAdjustDialog(
  BuildContext context,
  ProductsRepository repo,
  Product p,
) => _stockDialog(context, p, adjust: true, repo: repo);

Future<bool> _stockDialog(
  BuildContext context,
  Product p, {
  required bool adjust,
  required ProductsRepository repo,
}) async {
  final done = await showDialog<bool>(
    context: context,
    builder: (_) => _StockDialog(product: p, adjust: adjust, repo: repo),
  );
  return done ?? false;
}

class _StockDialog extends StatefulWidget {
  const _StockDialog({
    required this.product,
    required this.adjust,
    required this.repo,
  });

  final Product product;
  final bool adjust;
  final ProductsRepository repo;

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  final _qty = TextEditingController();
  final _reason = TextEditingController();
  String _type = 'damaged';
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    _qty.dispose();
    _reason.dispose();
    super.dispose();
  }

  int? get _quantity {
    final q = int.tryParse(_qty.text.trim());
    return (q == null || q < 1) ? null : q;
  }

  Future<void> _submit() async {
    setState(() => _showErrors = true);
    final q = _quantity;
    if (q == null || (widget.adjust && _reason.text.trim().isEmpty)) return;
    setState(() => _saving = true);
    try {
      if (widget.adjust) {
        await widget.repo.adjust(
          widget.product.id,
          type: _type,
          quantity: q,
          reason: _reason.text.trim(),
        );
      } else {
        await widget.repo.stockIn(
          widget.product.id,
          quantity: q,
          note: _reason.text.trim().isEmpty ? null : _reason.text.trim(),
        );
      }
      if (!mounted) return;
      AppSnack.success(context, AppLocalizations.of(context).commonSaved);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.adjust ? t.productAdjust : t.productStockIn),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.product.name),
            const SizedBox(height: AppSpacing.md),
            if (widget.adjust) ...[
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _type,
                items: [
                  DropdownMenuItem(
                    value: 'damaged',
                    child: Text(t.productDamaged),
                  ),
                  DropdownMenuItem(value: 'lost', child: Text(t.productLost)),
                  DropdownMenuItem(
                    value: 'correction',
                    child: Text(t.productCorrection),
                  ),
                ],
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            TextField(
              controller: _qty,
              keyboardType: TextInputType.number,
              enabled: !_saving,
              decoration: InputDecoration(
                labelText: t.productQuantity,
                errorText: _showErrors && _quantity == null
                    ? t.commonInvalidNumber
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _reason,
              enabled: !_saving,
              decoration: InputDecoration(
                labelText: widget.adjust
                    ? t.productReason
                    : '${t.commonNotes} (${t.commonOptional})',
                errorText:
                    _showErrors && widget.adjust && _reason.text.trim().isEmpty
                    ? t.commonRequired
                    : null,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        TextButton(onPressed: _saving ? null : _submit, child: Text(t.save)),
      ],
    );
  }
}
