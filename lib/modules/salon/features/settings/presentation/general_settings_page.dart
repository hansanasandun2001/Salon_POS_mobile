import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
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
        if (widget.initial.currency.isNotEmpty)
          DisplayRow(
            label: t.settingsCurrency,
            value: widget.initial.currency,
          ),
        if (widget.initial.timeZone.isNotEmpty)
          DisplayRow(
            label: t.settingsTimeZone,
            value: widget.initial.timeZone,
          ),
      ],
    );
  }
}
