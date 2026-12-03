import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';
import 'package:pos/modules/salon/features/products/presentation/products_providers.dart';

/// Add (product == null) or edit a product. Stock is typed only when adding;
/// later changes go through "Stock in" / "Adjust stock".
class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  late final _name = TextEditingController(text: widget.product?.name);
  late final _sku = TextEditingController(text: widget.product?.sku);
  late final _brand = TextEditingController(text: widget.product?.brand);
  late final _supplier = TextEditingController(text: widget.product?.supplier);
  late final _cost = TextEditingController(
    text: widget.product == null ? '0' : '${widget.product!.costPrice}',
  );
  late final _selling = TextEditingController(
    text: widget.product == null ? '' : '${widget.product!.sellingPrice}',
  );
  late final _low = TextEditingController(
    text: widget.product == null ? '0' : '${widget.product!.lowStockLevel}',
  );
  final _stock = TextEditingController(text: '0');
  late String _category = widget.product?.category ?? '';
  late bool _active = widget.product?.isActive ?? true;
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _sku,
      _brand,
      _supplier,
      _cost,
      _selling,
      _low,
      _stock,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _sku.text.trim().isNotEmpty &&
      Validators.amount(_cost.text) &&
      Validators.amount(_selling.text) &&
      int.tryParse(_low.text.trim()) != null &&
      (widget.product != null || (int.tryParse(_stock.text.trim()) ?? -1) >= 0);

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_valid) return;
    setState(() => _saving = true);
    num n(TextEditingController c) =>
        num.parse(c.text.replaceAll(',', '').trim());
    final input = ProductInput(
      name: _name.text.trim(),
      sku: _sku.text.trim(),
      category: _category,
      brand: _brand.text.trim(),
      costPrice: n(_cost),
      sellingPrice: n(_selling),
      stock: widget.product == null ? int.parse(_stock.text.trim()) : null,
      lowStockLevel: int.parse(_low.text.trim()),
      isActive: _active,
      supplier: _supplier.text.trim(),
    );
    final repo = ref.read(productsRepositoryProvider);
    try {
      final p = widget.product;
      if (p == null) {
        await repo.create(input);
      } else {
        await repo.update(p.id, input);
      }
      if (!mounted) return;
      AppSnack.success(context, AppLocalizations.of(context).commonSaved);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  AppTextField _num(
    String label,
    TextEditingController c,
    bool bad,
    String err, {
    bool decimal = true,
  }) {
    return AppTextField(
      label: label,
      controller: c,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      enabled: !_saving,
      errorText: _showErrors && bad ? err : null,
      onChanged: (_) => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cats = ref.watch(productCategoriesProvider).value ?? const [];
    final values = {for (final c in cats) c.value};
    return AppFormPage(
      title: widget.product == null ? t.productAdd : t.productEdit,
      saving: _saving,
      onSave: _save,
      children: [
        AppTextField(
          label: t.commonName,
          controller: _name,
          enabled: !_saving,
          errorText: _showErrors && _name.text.trim().isEmpty
              ? t.commonRequired
              : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: t.productSku,
          controller: _sku,
          enabled: !_saving,
          errorText: _showErrors && _sku.text.trim().isEmpty
              ? t.commonRequired
              : null,
          onChanged: (_) => setState(() {}),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: values.contains(_category) ? _category : '',
          decoration: InputDecoration(labelText: t.commonCategory),
          items: [
            DropdownMenuItem(value: '', child: Text(t.categoryNone)),
            for (final c in cats)
              DropdownMenuItem(value: c.value, child: Text(c.label)),
          ],
          onChanged: _saving
              ? null
              : (v) => setState(() => _category = v ?? ''),
        ),
        AppTextField(
          label: '${t.productBrand} (${t.commonOptional})',
          controller: _brand,
          enabled: !_saving,
        ),
        _num(
          t.productCost,
          _cost,
          !Validators.amount(_cost.text),
          t.commonInvalidNumber,
        ),
        _num(
          t.productSelling,
          _selling,
          !Validators.amount(_selling.text),
          t.commonInvalidNumber,
        ),
        if (widget.product == null)
          _num(
            t.productStock,
            _stock,
            (int.tryParse(_stock.text.trim()) ?? -1) < 0,
            t.commonInvalidNumber,
            decimal: false,
          ),
        _num(
          t.productLowLevel,
          _low,
          int.tryParse(_low.text.trim()) == null,
          t.commonInvalidNumber,
          decimal: false,
        ),
        AppTextField(
          label: '${t.productSupplier} (${t.commonOptional})',
          controller: _supplier,
          enabled: !_saving,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.commonActive),
          value: _active,
          onChanged: _saving ? null : (v) => setState(() => _active = v),
        ),
      ],
    );
  }
}
