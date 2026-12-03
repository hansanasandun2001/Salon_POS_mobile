import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/core/widgets/app_phone_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/presentation/customers_providers.dart';

/// Add (customer == null) or edit a customer. Pops `true` after saving.
class CustomerFormPage extends ConsumerStatefulWidget {
  const CustomerFormPage({super.key, this.customer});

  final Customer? customer;

  @override
  ConsumerState<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends ConsumerState<CustomerFormPage> {
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _phone = TextEditingController(
    text: Phone.sanitizePhoneInput(
      Phone.normalizePhoneKey(widget.customer?.phone),
    ),
  );
  late final _email = TextEditingController(text: widget.customer?.email);
  late String _gender = customerGenders.contains(widget.customer?.gender)
      ? widget.customer!.gender
      : 'prefer_not_to_say';
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  String _genderLabel(AppLocalizations t, String g) => switch (g) {
    'female' => t.genderFemale,
    'male' => t.genderMale,
    'other' => t.genderOther,
    _ => t.genderPreferNot,
  };

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      AppPhoneField.isOk(_phone.text) &&
      (_email.text.trim().isEmpty || Validators.email(_email.text));

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_valid) return;
    setState(() => _saving = true);
    final repo = ref.read(customersRepositoryProvider);
    final input = CustomerInput(
      name: _name.text.trim(),
      phone: Phone.formatCleanPhone(_phone.text),
      email: _email.text.trim(),
      gender: _gender,
    );
    try {
      final c = widget.customer;
      if (c == null) {
        await repo.create(input);
      } else {
        await repo.update(c.id, input);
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
    return AppFormPage(
      title: widget.customer == null ? t.customerAdd : t.customerEdit,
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
        AppPhoneField(
          label: t.commonPhone,
          controller: _phone,
          enabled: !_saving,
          showErrors: _showErrors,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: '${t.commonEmail} (${t.commonOptional})',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          enabled: !_saving,
          errorText:
              _showErrors &&
                  _email.text.trim().isNotEmpty &&
                  !Validators.email(_email.text)
              ? t.fieldEmailInvalid
              : null,
          onChanged: (_) => setState(() {}),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _gender,
          decoration: InputDecoration(labelText: t.customerGender),
          items: [
            for (final g in customerGenders)
              DropdownMenuItem(value: g, child: Text(_genderLabel(t, g))),
          ],
          onChanged: _saving
              ? null
              : (v) => setState(() => _gender = v ?? _gender),
        ),
      ],
    );
  }
}
