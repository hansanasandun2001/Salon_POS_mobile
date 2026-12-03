import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_password_field.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/core/widgets/app_phone_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/staff/domain/staff_member.dart';
import 'package:pos/modules/salon/features/staff/presentation/staff_providers.dart';

/// Add (member == null) or edit a staff member. Pops `true` after saving.
class StaffFormPage extends ConsumerStatefulWidget {
  const StaffFormPage({super.key, this.member});

  final StaffMember? member;

  @override
  ConsumerState<StaffFormPage> createState() => _StaffFormPageState();
}

class _StaffFormPageState extends ConsumerState<StaffFormPage> {
  late final _name = TextEditingController(text: widget.member?.name);
  late final _email = TextEditingController(text: widget.member?.email);
  late final _phone = TextEditingController(
    text: Phone.sanitizePhoneInput(
      Phone.normalizePhoneKey(widget.member?.phone),
    ),
  );
  late final _commission = TextEditingController(
    text: widget.member == null ? '0' : '${widget.member!.commissionRate}',
  );
  late final _bio = TextEditingController(text: widget.member?.bio);
  final _password = TextEditingController();
  late String _role = widget.member?.role ?? '';
  late bool _canPos = widget.member?.canAccessPos ?? false;
  late bool _active = widget.member?.isActive ?? true;
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _commission, _bio, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _emailOk =>
      _email.text.trim().isEmpty || Validators.email(_email.text);
  bool get _phoneOk => AppPhoneField.isOk(_phone.text, required: false);
  bool get _passwordOk =>
      _password.text.isEmpty || Validators.password(_password.text);
  bool get _commissionOk =>
      Validators.amount(_commission.text) &&
      (num.tryParse(_commission.text) ?? 0) <= 100;

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _emailOk &&
      _phoneOk &&
      _passwordOk &&
      _commissionOk;

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_valid) return;
    setState(() => _saving = true);
    final input = StaffInput(
      name: _name.text.trim(),
      role: _role,
      email: _email.text.trim(),
      phone: Phone.formatCleanPhone(_phone.text),
      commissionRate: num.parse(_commission.text.trim()),
      status: _active
          ? 'active'
          : (widget.member != null && !widget.member!.isActive
                ? widget.member!.status
                : 'inactive'),
      canAccessPos: _canPos,
      bio: _bio.text.trim(),
      password: _password.text,
    );
    final repo = ref.read(staffRepositoryProvider);
    try {
      final m = widget.member;
      if (m == null) {
        await repo.create(input);
      } else {
        await repo.update(m.id, input);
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
    final roles = ref.watch(staffRolesProvider).value ?? const [];
    final values = {for (final r in roles) r.value};
    return AppFormPage(
      title: widget.member == null ? t.staffAdd : t.staffEdit,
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
          initialValue: values.contains(_role) ? _role : null,
          decoration: InputDecoration(labelText: t.staffRole),
          items: [
            for (final r in roles)
              DropdownMenuItem(value: r.value, child: Text(r.label)),
          ],
          onChanged: _saving ? null : (v) => setState(() => _role = v ?? ''),
        ),
        AppTextField(
          label: '${t.commonEmail} (${t.commonOptional})',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          enabled: !_saving,
          errorText: _showErrors && !_emailOk ? t.fieldEmailInvalid : null,
          onChanged: (_) => setState(() {}),
        ),
        AppPhoneField(
          label: '${t.commonPhone} (${t.commonOptional})',
          controller: _phone,
          required: false,
          enabled: !_saving,
          showErrors: _showErrors,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: t.staffCommission,
          controller: _commission,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          enabled: !_saving,
          errorText: _showErrors && !_commissionOk
              ? t.commonInvalidNumber
              : null,
          onChanged: (_) => setState(() {}),
        ),
        AppPasswordField(
          label: '${t.staffPassword} (${t.commonOptional})',
          controller: _password,
          isNewPassword: true,
          enabled: !_saving,
          errorText: _showErrors && !_passwordOk ? t.staffPasswordShort : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: '${t.staffBio} (${t.commonOptional})',
          controller: _bio,
          enabled: !_saving,
          maxLines: 3,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.staffCanPos),
          value: _canPos,
          onChanged: _saving ? null : (v) => setState(() => _canPos = v),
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
