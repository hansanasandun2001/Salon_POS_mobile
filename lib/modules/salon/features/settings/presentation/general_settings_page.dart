import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/media_url.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';

/// Business profile: name, contact, tax rate, opening hours.
class GeneralSettingsPage extends ConsumerWidget {
  const GeneralSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return ref
        .watch(generalSettingsProvider)
        .when(
          loading: () => Scaffold(
            appBar: AppHeaderBar(title: t.settingsGeneral),
            body: const LoadingView(),
          ),
          error: (e, _) => Scaffold(
            appBar: AppHeaderBar(title: t.settingsGeneral),
            body: ErrorView(
              message: errorText(context, e),
              retryLabel: t.retry,
              onRetry: () => ref.invalidate(generalSettingsProvider),
            ),
          ),
          data: (s) => _Form(initial: s),
        );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.initial});
  final GeneralSettings initial;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _name = TextEditingController(text: widget.initial.name);
  late final _phone = TextEditingController(text: widget.initial.phone);
  late final _email = TextEditingController(text: widget.initial.email);
  late final _address = TextEditingController(text: widget.initial.address);
  late final _tax = TextEditingController(text: '${widget.initial.taxRate}');
  late final _open = TextEditingController(text: widget.initial.opening);
  late final _close = TextEditingController(text: widget.initial.closing);
  bool _showErrors = false;
  bool _saving = false;
  late List<BusinessDay> _hours = widget.initial.hours;
  late String _currency = widget.initial.currency;
  late String _timeZone = widget.initial.timeZone;
  late String _language = widget.initial.language;
  late String _logoUrl = widget.initial.logoUrl;

  static const _currencies = [
    'LKR (Rs.)',
    r'USD ($)',
    'EUR (€)',
    'GBP (£)',
  ];
  static const _zones = [
    'Asia/Colombo (GMT+5:30)',
    'Asia/Dubai (GMT+4:00)',
    'Asia/Singapore (GMT+8:00)',
    'UTC (GMT+0:00)',
  ];
  static const _languages = ['en', 'si', 'ta'];

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address, _tax, _open, _close]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _emailOk =>
      _email.text.trim().isEmpty || Validators.email(_email.text);
  bool get _phoneOk =>
      _phone.text.trim().isEmpty || Validators.phone(_phone.text);
  bool get _taxOk =>
      Validators.amount(_tax.text) && (num.tryParse(_tax.text) ?? 0) <= 100;
  bool get _valid =>
      _name.text.trim().isNotEmpty && _emailOk && _phoneOk && _taxOk;

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_valid) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(settingsRepositoryProvider)
          .saveGeneral(
            GeneralSettings(
              name: _name.text.trim(),
              phone: _phone.text.trim(),
              email: _email.text.trim(),
              address: _address.text.trim(),
              taxRate: num.parse(_tax.text.trim()),
              opening: _open.text.trim(),
              closing: _close.text.trim(),
              currency: _currency,
              timeZone: _timeZone,
              language: _language,
              hours: _hours,
            ),
          );
      ref.invalidate(generalSettingsProvider);
      if (!mounted) return;
      AppSnack.success(context, AppLocalizations.of(context).commonSaved);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  Future<void> _uploadLogo() async {
    final t = AppLocalizations.of(context);
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null) return;
    const allowed = ['png', 'jpg', 'jpeg', 'webp', 'svg', 'gif'];
    final ext = picked.name.split('.').last.toLowerCase();
    if (!allowed.contains(ext) || await File(picked.path).length() > 5 << 20) {
      if (mounted) AppSnack.success(context, t.logoInvalid);
      return;
    }
    setState(() => _saving = true);
    try {
      final url = await ref
          .read(settingsRepositoryProvider)
          .uploadLogo(picked.path, picked.name);
      ref.invalidate(generalSettingsProvider);
      if (!mounted) return;
      setState(() {
        _logoUrl = url;
        _saving = false;
      });
      AppSnack.success(context, t.commonSaved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  Future<void> _removeLogo() async {
    final t = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      message: t.logoRemoveConfirm,
      confirmLabel: t.logoRemove,
    );
    if (!ok) return;
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).deleteLogo();
      ref.invalidate(generalSettingsProvider);
      if (!mounted) return;
      setState(() {
        _logoUrl = '';
        _saving = false;
      });
      AppSnack.success(context, t.commonDeleted);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  Future<void> _reset() async {
    final t = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: t.settingsResetDefaults,
      message: t.settingsResetConfirm,
      confirmLabel: t.settingsResetDefaults,
    );
    if (!ok) return;
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).resetGeneral();
      ref.invalidate(generalSettingsProvider);
      if (!mounted) return;
      AppSnack.success(context, t.commonSaved);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  Widget _logoRow(AppLocalizations t) {
    final url = resolveMediaUrl(_logoUrl);
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.petal,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: url.isEmpty
              ? const Icon(Icons.storefront_outlined)
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: _saving ? null : _uploadLogo,
                child: Text(t.logoUpload),
              ),
              if (_logoUrl.isNotEmpty)
                TextButton(
                  onPressed: _saving ? null : _removeLogo,
                  child: Text(t.logoRemove),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Dropdown that also keeps a value the list does not know (from backend).
  Widget _dropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> on, {
    String Function(String)? text,
  }) {
    final items = {if (value.isNotEmpty) value, ...options}.toList();
    return DropdownButtonFormField<String>(
      initialValue: value.isEmpty ? null : value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final o in items)
          DropdownMenuItem(value: o, child: Text(text?.call(o) ?? o)),
      ],
      onChanged: _saving ? null : (v) => v == null ? null : on(v),
    );
  }

  Future<void> _pickTime(TextEditingController c) async {
    final p = c.text.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(p.first) ?? 9,
      minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(
        () => c.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00',
      );
    }
  }

  String _hhmm(String v) => v.length >= 5 ? v.substring(0, 5) : v;

  Future<void> _pickDayTime(int i, {required bool open}) async {
    final d = _hours[i];
    final p = (open ? d.opening : d.closing).split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(p.first) ?? 9,
        minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0,
      ),
    );
    if (picked == null) return;
    final v =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      _hours = [..._hours]
        ..[i] = open ? d.copyWith(opening: v) : d.copyWith(closing: v);
    });
  }

  Widget _dayRow(AppLocalizations t, int i) {
    final d = _hours[i];
    return Row(
      children: [
        Expanded(child: Text(d.dayName, style: AppTextStyles.body)),
        if (d.isClosed)
          Text(t.settingsClosed, style: AppTextStyles.bodySmall)
        else ...[
          TextButton(
            onPressed: _saving ? null : () => _pickDayTime(i, open: true),
            child: Text(_hhmm(d.opening)),
          ),
          const Text('-'),
          TextButton(
            onPressed: _saving ? null : () => _pickDayTime(i, open: false),
            child: Text(_hhmm(d.closing)),
          ),
        ],
        Switch(
          value: !d.isClosed,
          onChanged: _saving
              ? null
              : (open) => setState(() {
                  _hours = [..._hours]..[i] = d.copyWith(isClosed: !open);
                }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AppFormPage(
      title: t.settingsGeneral,
      saving: _saving,
      onSave: _save,
      children: [
        _logoRow(t),
        AppTextField(
          label: t.settingsSalonName,
          controller: _name,
          enabled: !_saving,
          errorText: _showErrors && _name.text.trim().isEmpty
              ? t.commonRequired
              : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: t.commonPhone,
          controller: _phone,
          keyboardType: TextInputType.phone,
          enabled: !_saving,
          errorText: _showErrors && !_phoneOk ? t.commonInvalidPhone : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: t.commonEmail,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          enabled: !_saving,
          errorText: _showErrors && !_emailOk ? t.fieldEmailInvalid : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          label: t.settingsAddress,
          controller: _address,
          enabled: !_saving,
          maxLines: 2,
        ),
        _dropdown(
          t.language,
          _language,
          _languages,
          (v) => setState(() => _language = v),
          text: (c) => switch (c) {
            'si' => 'සිංහල',
            'ta' => 'தமிழ்',
            _ => 'English',
          },
        ),
        _dropdown(
          t.settingsCurrency,
          _currency,
          _currencies,
          (v) => setState(() => _currency = v),
        ),
        _dropdown(
          t.settingsTimeZone,
          _timeZone,
          _zones,
          (v) => setState(() => _timeZone = v),
        ),
        AppTextField(
          label: t.settingsTaxRate,
          controller: _tax,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          enabled: !_saving,
          errorText: _showErrors && !_taxOk ? t.commonInvalidNumber : null,
          onChanged: (_) => setState(() {}),
        ),
        Text(
          t.settingsTaxNote,
          style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.settingsOpening),
          subtitle: Text(_open.text.isEmpty ? '-' : _open.text),
          trailing: const Icon(Icons.schedule_rounded),
          onTap: _saving ? null : () => _pickTime(_open),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.settingsClosing),
          subtitle: Text(_close.text.isEmpty ? '-' : _close.text),
          trailing: const Icon(Icons.schedule_rounded),
          onTap: _saving ? null : () => _pickTime(_close),
        ),
        if (_hours.isNotEmpty) ...[
          Text(t.settingsBusinessHours, style: AppTextStyles.section),
          for (var i = 0; i < _hours.length; i++) _dayRow(t, i),
        ],
        OutlinedButton(
          onPressed: _saving ? null : _reset,
          child: Text(t.settingsResetDefaults),
        ),
      ],
    );
  }
}
