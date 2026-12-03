import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/ledger/domain/ledger_models.dart';
import 'package:pos/modules/salon/features/ledger/presentation/ledger_providers.dart';
import 'package:pos/modules/salon/features/ledger/presentation/ledger_screens.dart';

/// Add (expense == null) or edit an expense. Pops `true` after saving.
class ExpenseFormPage extends ConsumerStatefulWidget {
  const ExpenseFormPage({super.key, this.expense});

  final ExpenseRecord? expense;

  @override
  ConsumerState<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends ConsumerState<ExpenseFormPage> {
  late final _title = TextEditingController(text: widget.expense?.title);
  late final _amount = TextEditingController(
    text: widget.expense == null ? '' : '${widget.expense!.amount}',
  );
  late final _desc = TextEditingController(text: widget.expense?.description);
  late String _category = widget.expense?.category ?? '';
  late String _method =
      ledgerPaymentMethods.contains(widget.expense?.paymentMethod)
      ? widget.expense!.paymentMethod
      : 'cash';
  late DateTime _date =
      DateTime.tryParse(widget.expense?.date ?? '') ?? DateTime.now();
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  bool get _valid =>
      _title.text.trim().isNotEmpty &&
      _category.isNotEmpty &&
      Validators.amount(_amount.text) &&
      (num.tryParse(_amount.text.replaceAll(',', '')) ?? 0) > 0;

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_valid) return;
    setState(() => _saving = true);
    final input = ExpenseInput(
      title: _title.text.trim(),
      category: _category,
      amount: num.parse(_amount.text.replaceAll(',', '').trim()),
      paymentMethod: _method,
      date: DateFormat('yyyy-MM-dd').format(_date),
      description: _desc.text.trim(),
    );
    final repo = ref.read(ledgerRepositoryProvider);
    try {
      final e = widget.expense;
      if (e == null) {
        await repo.createExpense(input);
      } else {
        await repo.updateExpense(e.id, input);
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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cats = ref.watch(expenseCategoriesProvider).value ?? const [];
    final values = {for (final c in cats) c.value};
    // An old record may use a category that is no longer listed: keep it.
    final catItems = [
      for (final c in cats)
        DropdownMenuItem(value: c.value, child: Text(c.label)),
      if (_category.isNotEmpty && !values.contains(_category))
        DropdownMenuItem(value: _category, child: Text(_category)),
    ];
    return AppFormPage(
      title: widget.expense == null ? t.expenseAdd : t.expenseEdit,
      saving: _saving,
      onSave: _save,
      children: [
        AppTextField(
          label: t.expenseTitleField,
          controller: _title,
          enabled: !_saving,
          errorText: _showErrors && _title.text.trim().isEmpty
              ? t.commonRequired
              : null,
          onChanged: (_) => setState(() {}),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _category.isEmpty ? null : _category,
          decoration: InputDecoration(
            labelText: t.commonCategory,
            errorText: _showErrors && _category.isEmpty
                ? t.commonRequired
                : null,
          ),
          items: catItems,
          onChanged: _saving
              ? null
              : (v) => setState(() => _category = v ?? ''),
        ),
        AppTextField(
          label: t.commonAmount,
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          enabled: !_saving,
          errorText:
              _showErrors &&
                  !(Validators.amount(_amount.text) &&
                      (num.tryParse(_amount.text.replaceAll(',', '')) ?? 0) > 0)
              ? t.commonInvalidNumber
              : null,
          onChanged: (_) => setState(() {}),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _method,
          decoration: InputDecoration(labelText: t.expensePayment),
          items: [
            for (final m in ledgerPaymentMethods)
              DropdownMenuItem(value: m, child: Text(paymentLabel(t, m))),
          ],
          onChanged: _saving
              ? null
              : (v) => setState(() => _method = v ?? _method),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.commonDate),
          subtitle: Text(DateFormat('yyyy-MM-dd').format(_date)),
          trailing: const Icon(Icons.calendar_today_outlined),
          onTap: _saving
              ? null
              : () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(DateTime.now().year - 5),
                    lastDate: DateTime.now().add(const Duration(days: 1)),
                  );
                  if (d != null) setState(() => _date = d);
                },
        ),
        AppTextField(
          label: '${t.commonDescription} (${t.commonOptional})',
          controller: _desc,
          enabled: !_saving,
          maxLines: 3,
        ),
      ],
    );
  }
}
