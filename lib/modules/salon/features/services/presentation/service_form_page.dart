import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';
import 'package:pos/modules/salon/features/services/presentation/services_providers.dart';

/// Add (service == null) or edit a service. Pops `true` after saving.
class ServiceFormPage extends ConsumerStatefulWidget {
  const ServiceFormPage({super.key, this.service});

  final ServiceItem? service;

  @override
  ConsumerState<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends ConsumerState<ServiceFormPage> {
  late final _name = TextEditingController(text: widget.service?.name);
  late final _duration = TextEditingController(
    text: widget.service == null ? '' : '${widget.service!.durationMinutes}',
  );
  late final _price = TextEditingController(
    text: widget.service == null ? '' : '${widget.service!.price}',
  );
  late final _desc = TextEditingController(text: widget.service?.description);
  late String _category = widget.service?.category ?? '';
  late bool _active = widget.service?.isActive ?? true;
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _duration.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      Validators.amount(_price.text) &&
      (int.tryParse(_duration.text.trim()) ?? 0) >= 5;

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_valid) return;
    setState(() => _saving = true);
    final input = ServiceInput(
      name: _name.text.trim(),
      category: _category,
      durationMinutes: int.parse(_duration.text.trim()),
      price: num.parse(_price.text.replaceAll(',', '').trim()),
      description: _desc.text.trim(),
      isActive: _active,
    );
    final repo = ref.read(servicesRepositoryProvider);
    try {
      final s = widget.service;
      if (s == null) {
        await repo.create(input);
      } else {
        await repo.update(s.id, input);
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
    final cats = ref.watch(serviceCategoriesProvider).value ?? const [];
    final values = {for (final c in cats) c.value};
    return AppFormPage(
      title: widget.service == null ? t.serviceAdd : t.serviceEdit,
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
          label: t.serviceDuration,
          controller: _duration,
          keyboardType: TextInputType.number,
          enabled: !_saving,
          errorText:
              _showErrors && (int.tryParse(_duration.text.trim()) ?? 0) < 5
              ? t.commonInvalidNumber
              : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: t.servicePrice,
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          enabled: !_saving,
          errorText: _showErrors && !Validators.amount(_price.text)
              ? t.commonInvalidNumber
              : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: '${t.commonDescription} (${t.commonOptional})',
          controller: _desc,
          enabled: !_saving,
          maxLines: 3,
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
