import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/regional_options.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_phone_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';
import 'package:pos/platform/auth/register/data/register_repository.dart';
import 'package:pos/platform/auth/register/presentation/register_draft.dart';

/// Step 3 "Salon Details" (web step3-salon-details.tsx) + public link (slug)
/// with a live availability check, + the module's own extra fields.
class RegisterSalonStep extends ConsumerStatefulWidget {
  const RegisterSalonStep({
    super.key,
    required this.draft,
    required this.busy,
    required this.onSubmit,
    required this.onBack,
  });

  final RegisterDraft draft;
  final bool busy;
  final VoidCallback onSubmit;
  final VoidCallback onBack;

  @override
  ConsumerState<RegisterSalonStep> createState() => _State();
}

class _State extends ConsumerState<RegisterSalonStep> {
  bool _showErrors = false;
  bool _slugEdited = false;
  Timer? _debounce;
  bool _checking = false;
  SlugCheck? _slug;

  RegisterDraft get d => widget.draft;

  @override
  void initState() {
    super.initState();
    _slugEdited = d.slug.text.isNotEmpty;
    if (d.slug.text.length >= 2) _scheduleSlug();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onName(String v) {
    if (!_slugEdited) {
      d.slug.text = slugify(v);
      _scheduleSlug();
    }
    setState(() {});
  }

  void _onSlug(String v) {
    _slugEdited = v.isNotEmpty;
    _scheduleSlug();
  }

  void _scheduleSlug() {
    _debounce?.cancel();
    setState(() => _slug = null);
    if (slugify(d.slug.text).length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 500), _checkSlug);
  }

  Future<void> _checkSlug() async {
    final s = slugify(d.slug.text);
    setState(() => _checking = true);
    SlugCheck? res;
    try {
      res = await ref.read(registerRepositoryProvider).checkSlug(s);
    } catch (_) {
      res = null; // the server decides on submit
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      if (slugify(d.slug.text) == s) _slug = res;
    });
  }

  bool get _nameErr => d.salonName.text.trim().length < 2;
  bool get _addrErr => d.address.text.trim().isEmpty;
  bool get _cityErr => d.city.text.trim().isEmpty;
  bool get _emailErr =>
      d.salonEmail.text.trim().isNotEmpty &&
      !Validators.email(d.salonEmail.text);
  bool get _phoneErr => !AppPhoneField.isOk(d.salonPhone.text, required: false);
  bool get _slugTaken => _slug != null && !_slug!.available;
  bool _extraErr(BusinessField f) =>
      f.isRequired && (d.extra[f.key]?.text.trim().isEmpty ?? true);

  void _submit() {
    setState(() => _showErrors = true);
    if (_nameErr ||
        _addrErr ||
        _cityErr ||
        _emailErr ||
        _phoneErr ||
        _slugTaken) {
      return;
    }
    if (d.fields.any(_extraErr)) return;
    d.slug.text = slugify(d.slug.text);
    FocusScope.of(context).unfocus();
    widget.onSubmit();
  }

  Widget? _slugInfo(AppLocalizations t) {
    if (_checking) {
      return Text(t.registerSlugChecking, style: AppTextStyles.label);
    }
    final s = _slug;
    if (s == null) return null;
    final ok = s.available;
    return Text(
      ok
          ? t.registerSlugFree
          : (s.message.isNotEmpty ? s.message : t.registerSlugTaken),
      style: AppTextStyles.label.copyWith(
        color: ok ? AppColors.success : AppColors.error,
      ),
    );
  }

  Widget _drop(
    String label,
    String value,
    Map<String, String> items,
    ValueChanged<String> onChanged,
  ) => DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final e in items.entries)
        DropdownMenuItem(
          value: e.key,
          child: Text(e.value, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: widget.busy
        ? null
        : (v) => setState(() => onChanged(v ?? value)),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = _showErrors;
    const gap = SizedBox(height: AppSpacing.md);
    final opt = '(${t.commonOptional})';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.registerSalonTitle, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.xs),
        Text(
          t.registerSalonSubtitle,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: '${t.registerSalonName} *',
          controller: d.salonName,
          hintText: t.registerSalonNameHint,
          enabled: !widget.busy,
          onChanged: _onName,
          errorText: s && _nameErr ? t.registerSalonNameError : null,
        ),
        gap,
        AppTextField(
          label: '${t.registerSlug} $opt',
          controller: d.slug,
          hintText: 'glamour-salon',
          inputFormatters: const [_SlugFormatter()],
          enabled: !widget.busy,
          onChanged: _onSlug,
          errorText: s && _slugTaken ? t.registerSlugTaken : null,
        ),
        if (_slugInfo(t) case final w?) ...[
          const SizedBox(height: AppSpacing.xs),
          w,
        ],
        gap,
        AppTextField(
          label: '${t.registerAddress} *',
          controller: d.address,
          hintText: t.registerAddressHint,
          autofillHints: const [AutofillHints.streetAddressLine1],
          enabled: !widget.busy,
          onChanged: (_) => setState(() {}),
          errorText: s && _addrErr ? t.registerAddressError : null,
        ),
        gap,
        AppTextField(
          label: '${t.registerCity} *',
          controller: d.city,
          autofillHints: const [AutofillHints.addressCity],
          enabled: !widget.busy,
          onChanged: (_) => setState(() {}),
          errorText: s && _cityErr ? t.registerCityError : null,
        ),
        gap,
        _drop(t.registerDistrict, d.district, {
          for (final x in sriLankaDistricts) x: x,
        }, (v) => d.district = v),
        gap,
        AppPhoneField(
          label: '${t.registerSalonPhone} $opt',
          controller: d.salonPhone,
          required: false,
          showErrors: s,
          enabled: !widget.busy,
          onChanged: (_) => setState(() {}),
        ),
        gap,
        AppTextField(
          label: '${t.registerSalonEmail} $opt',
          controller: d.salonEmail,
          keyboardType: TextInputType.emailAddress,
          enabled: !widget.busy,
          onChanged: (_) => setState(() {}),
          errorText: s && _emailErr ? t.fieldEmailInvalid : null,
        ),
        gap,
        _drop(
          t.settingsCurrency,
          d.currency,
          generalCurrencies,
          (v) => d.currency = v,
        ),
        gap,
        _drop(
          t.settingsTimeZone,
          d.timezone,
          generalTimeZones,
          (v) => d.timezone = v,
        ),
        for (final f in d.fields) ...[
          gap,
          AppTextField(
            label: '${f.label(context)}${f.isRequired ? ' *' : ' $opt'}',
            controller: d.extra[f.key],
            enabled: !widget.busy,
            keyboardType: f.type == BusinessFieldType.number
                ? TextInputType.number
                : null,
            onChanged: (_) => setState(() {}),
            errorText: s && _extraErr(f) ? t.loginFieldRequired : null,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: widget.busy ? t.registerCreating : t.registerComplete,
          isLoading: widget.busy,
          onPressed: widget.busy ? null : _submit,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: t.registerBack,
          variant: AppButtonVariant.secondary,
          onPressed: widget.busy ? null : widget.onBack,
        ),
      ],
    );
  }
}

/// While typing: lower-case, only a-z 0-9 and single dashes.
class _SlugFormatter extends TextInputFormatter {
  const _SlugFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final s = n.text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+'), '');
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}
