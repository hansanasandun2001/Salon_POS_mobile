import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:pos/modules/salon/features/settings/presentation/widgets/business_hours_editor.dart';
import 'package:pos/modules/salon/features/settings/presentation/widgets/logo_picker_row.dart';
import 'package:pos/modules/salon/features/settings/presentation/widgets/settings_tabs_page.dart';

/// Currency codes the backend stores (`LKR`) with the web labels.
const generalCurrencies = {
  'LKR': 'LKR (Rs.)',
  'USD': r'USD ($)',
  'EUR': 'EUR (€)',
  'GBP': 'GBP (£)',
};

/// Time zones the backend stores (`Asia/Colombo`) with the web labels.
const generalTimeZones = {
  'Asia/Colombo': 'Asia/Colombo (GMT+5:30)',
  'Asia/Dubai': 'Asia/Dubai (GMT+4:00)',
  'Asia/Singapore': 'Asia/Singapore (GMT+8:00)',
  'UTC': 'UTC (GMT+0:00)',
};

/// The web saves the label ("LKR (Rs.)"), the live server has the code
/// ("LKR"): both become the code.
String settingCode(String v) => v.trim().split(' ').first;

/// Backend allows only these (live check 2026-12-01: SVG is rejected).
const logoExtensions = ['png', 'jpg', 'jpeg', 'webp', 'gif'];
const logoMaxBytes = 5 << 20;

/// General Settings (WEB_REFERENCE §3.8.1): Salon Profile, Financial &
/// Regional, Daily Operations. Save / Reset stay at the bottom.
class GeneralSettingsPage extends ConsumerWidget {
  const GeneralSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    Widget page(Widget body) => Scaffold(
      appBar: AppHeaderBar(
        title: t.settingsGeneral,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: body,
    );
    return ref
        .watch(generalSettingsProvider)
        .when(
          loading: () => page(const LoadingView()),
          error: (e, _) => page(
            ErrorView(
              message: errorText(context, e),
              retryLabel: t.retry,
              onRetry: () => ref.invalidate(generalSettingsProvider),
            ),
          ),
          data: (s) => _Form(key: ValueKey(s), initial: s),
        );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({super.key, required this.initial});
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
  late String _open = hhmm(widget.initial.opening);
  late String _close = hhmm(widget.initial.closing);
  late List<BusinessDay> _hours = widget.initial.hours;
  late String _currency = settingCode(widget.initial.currency);
  late String _timeZone = settingCode(widget.initial.timeZone);
  late String _language = widget.initial.language.isEmpty
      ? 'en'
      : widget.initial.language;
  late String _logoUrl = widget.initial.logoUrl;
  bool _showErrors = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address, _tax]) {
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

  /// Runs [job]; shows the backend error on failure. Returns success.
  Future<bool> _run(Future<void> Function() job) async {
    setState(() => _saving = true);
    try {
      await job();
      return true;
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    setState(() => _showErrors = true);
    if (!_valid) {
      AppSnack.success(context, t.commonFixErrors);
      return;
    }
    final ok = await _run(
      () => ref
          .read(settingsRepositoryProvider)
          .saveGeneral(
            GeneralSettings(
              name: _name.text.trim(),
              phone: _phone.text.trim(),
              email: _email.text.trim(),
              address: _address.text.trim(),
              taxRate: num.parse(_tax.text.trim()),
              opening: _open,
              closing: _close,
              currency: _currency,
              timeZone: _timeZone,
              language: _language,
              hours: _hours,
            ),
          ),
    );
    if (!ok || !mounted) return;
    // Web: the language setting also switches the UI language.
    ref.read(localeProvider.notifier).setLocale(Locale(_language));
    AppSnack.success(context, t.settingsSaved);
  }

  Future<void> _uploadLogo() async {
    final t = AppLocalizations.of(context);
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final ext = picked.name.split('.').last.toLowerCase();
    if (!logoExtensions.contains(ext) ||
        await File(picked.path).length() > logoMaxBytes) {
      if (mounted) AppSnack.success(context, t.logoInvalid);
      return;
    }
    var url = '';
    final ok = await _run(() async {
      url = await ref
          .read(settingsRepositoryProvider)
          .uploadLogo(picked.path, picked.name);
    });
    if (!ok || !mounted) return;
    setState(() => _logoUrl = url);
    AppSnack.success(context, t.logoUploaded);
  }

  Future<void> _removeLogo() async {
    final t = AppLocalizations.of(context);
    final yes = await confirmDialog(
      context,
      title: t.logoRemove,
      message: t.logoRemoveConfirm,
      confirmLabel: t.logoRemove,
    );
    if (!yes || !mounted) return;
    final ok = await _run(
      () => ref.read(settingsRepositoryProvider).deleteLogo(),
    );
    if (!ok || !mounted) return;
    setState(() => _logoUrl = '');
    AppSnack.success(context, t.logoRemoved);
  }

  Future<void> _reset() async {
    final t = AppLocalizations.of(context);
    final yes = await confirmDialog(
      context,
      title: t.settingsResetDefaults,
      message: t.settingsResetConfirm,
      confirmLabel: t.settingsResetDefaults,
    );
    if (!yes || !mounted) return;
    final ok = await _run(
      () => ref.read(settingsRepositoryProvider).resetGeneral(),
    );
    if (!ok || !mounted) return;
    // Web: reset also sets the language back to English.
    ref.read(localeProvider.notifier).setLocale(const Locale('en'));
    ref.invalidate(generalSettingsProvider); // reloads the form
    AppSnack.success(context, t.settingsSaved);
  }

  Widget _dropdown(
    String label,
    String value,
    Map<String, String> options,
    ValueChanged<String> on,
  ) {
    // Keep an unknown backend value instead of crashing the dropdown.
    final items = {
      if (value.isNotEmpty && !options.containsKey(value)) value: value,
      ...options,
    };
    return DropdownButtonFormField<String>(
      initialValue: value.isEmpty ? null : value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final e in items.entries)
          DropdownMenuItem(value: e.key, child: Text(e.value)),
      ],
      onChanged: _saving ? null : (v) => v == null ? null : on(v),
    );
  }

  Widget _languagePicker(AppLocalizations t) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _dropdown(t.language, _language, const {
        'en': 'English',
        'si': 'සිංහල',
        'ta': 'தமிழ்',
      }, (v) => setState(() => _language = v)),
      const SizedBox(height: AppSpacing.xs),
      Text(
        t.gsLanguageNote,
        style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
      ),
    ],
  );

  Widget _tab(List<Widget> children) => ListView(
    padding: const EdgeInsets.all(AppSpacing.screenPadding),
    children: [
      for (final c in children) ...[c, const SizedBox(height: AppSpacing.md)],
    ],
  );

  Widget _timeTile(String label, String value, ValueChanged<String> on) =>
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        subtitle: Text(value.isEmpty ? '-' : value),
        trailing: const Icon(Icons.schedule_rounded),
        onTap: _saving
            ? null
            : () async {
                final v = await pickHhmm(context, value);
                if (v != null) setState(() => on(v));
              },
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    void changed(String _) => setState(() {});
    return SettingsTabsPage(
      title: t.settingsGeneral,
      tabs: [t.gsTabProfile, t.gsTabFinancial, t.gsTabOperations],
      bottom: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: t.settingsResetDefaults,
                  variant: AppButtonVariant.secondary,
                  onPressed: _saving ? null : _reset,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: t.save,
                  isLoading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ),
            ],
          ),
        ),
      ),
      children: [
        _tab([
          LogoPickerRow(
            logoUrl: _logoUrl,
            busy: _saving,
            onUpload: _uploadLogo,
            onRemove: _removeLogo,
          ),
          AppTextField(
            label: t.settingsSalonName,
            controller: _name,
            enabled: !_saving,
            errorText: _showErrors && _name.text.trim().isEmpty
                ? t.commonRequired
                : null,
            onChanged: changed,
          ),
          AppTextField(
            label: t.gsPhone,
            controller: _phone,
            keyboardType: TextInputType.phone,
            enabled: !_saving,
            errorText: _showErrors && !_phoneOk ? t.commonInvalidPhone : null,
            onChanged: changed,
          ),
          AppTextField(
            label: t.gsEmail,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            enabled: !_saving,
            errorText: _showErrors && !_emailOk ? t.fieldEmailInvalid : null,
            onChanged: changed,
          ),
          AppTextField(
            label: t.settingsAddress,
            controller: _address,
            enabled: !_saving,
            maxLines: 2,
          ),
          _languagePicker(t),
        ]),
        _tab([
          _dropdown(
            t.settingsCurrency,
            _currency,
            generalCurrencies,
            (v) => setState(() => _currency = v),
          ),
          AppTextField(
            label: t.settingsTaxRate,
            controller: _tax,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            enabled: !_saving,
            errorText: _showErrors && !_taxOk ? t.commonInvalidNumber : null,
            onChanged: changed,
          ),
          Text(
            t.settingsTaxNote,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          _dropdown(
            t.settingsTimeZone,
            _timeZone,
            generalTimeZones,
            (v) => setState(() => _timeZone = v),
          ),
          _languagePicker(t),
        ]),
        _tab([
          _timeTile(t.settingsOpening, _open, (v) => _open = v),
          _timeTile(t.settingsClosing, _close, (v) => _close = v),
          if (_hours.isNotEmpty) ...[
            Text(t.settingsBusinessHours, style: AppTextStyles.section),
            BusinessHoursEditor(
              hours: _hours,
              enabled: !_saving,
              onChanged: (h) => setState(() => _hours = h),
            ),
          ],
        ]),
      ],
    );
  }
}
