import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:pos/modules/salon/features/settings/presentation/settings_async.dart';

/// Notification Settings (WEB_REFERENCE §3.8.4): in-app toggles, SMS,
/// WhatsApp, low-stock email. Saved on the backend.
class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsAsync<NotificationPrefs>(
    provider: notificationPrefsProvider,
    title: AppLocalizations.of(context).settingsNotifications,
    builder: (p) => _Form(initial: p),
  );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.initial});
  final NotificationPrefs initial;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late NotificationPrefs _p = widget.initial;
  late final _email = TextEditingController(text: widget.initial.managerEmail);
  bool _saving = false;
  bool _showErrors = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  bool get _emailOk =>
      _email.text.trim().isEmpty || Validators.email(_email.text);

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_emailOk) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(settingsRepositoryProvider)
          .saveNotificationPrefs(_p.copyWith(managerEmail: _email.text.trim()));
      ref.invalidate(notificationPrefsProvider);
      if (!mounted) return;
      AppSnack.success(context, AppLocalizations.of(context).commonSaved);
      Navigator.of(context).pop(true);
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
      final repo = ref.read(settingsRepositoryProvider);
      await repo.resetNotificationPrefs();
      final fresh = await repo.notificationPrefs();
      ref.invalidate(notificationPrefsProvider);
      if (!mounted) return;
      setState(() {
        _p = fresh;
        _email.text = fresh.managerEmail;
        _saving = false;
      });
      AppSnack.success(context, t.commonSaved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  Widget _switch(String label, bool v, ValueChanged<bool> on) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    value: v,
    onChanged: _saving ? null : on,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AppFormPage(
      title: t.settingsNotifications,
      saving: _saving,
      onSave: _save,
      saveLabel: t.nsSave,
      children: [
        Text(t.nsInAppSection, style: AppTextStyles.section),
        _switch(
          t.nsInAppAppointments,
          _p.inAppAppointments,
          (v) => setState(() => _p = _p.copyWith(inAppAppointments: v)),
        ),
        _switch(
          t.nsInAppLowStock,
          _p.inAppLowStock,
          (v) => setState(() => _p = _p.copyWith(inAppLowStock: v)),
        ),
        _switch(
          t.nsInAppPayments,
          _p.inAppPayments,
          (v) => setState(() => _p = _p.copyWith(inAppPayments: v)),
        ),
        Text(t.nsCustomerSection, style: AppTextStyles.section),
        _switch(
          t.nsBookingSms,
          _p.bookingSms,
          (v) => setState(() => _p = _p.copyWith(bookingSms: v)),
        ),
        _switch(
          t.nsReminderSms,
          _p.reminderSms,
          (v) => setState(() => _p = _p.copyWith(reminderSms: v)),
        ),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue:
              NotificationPrefs.reminderChoices.contains(_p.reminderHours)
              ? _p.reminderHours
              : null,
          decoration: InputDecoration(labelText: t.nsReminderTiming),
          items: [
            for (final h in NotificationPrefs.reminderChoices)
              DropdownMenuItem(value: h, child: Text(t.nsHoursBefore(h))),
          ],
          onChanged: _saving || !_p.reminderSms
              ? null
              : (v) => setState(() => _p = _p.copyWith(reminderHours: v)),
        ),
        _switch(
          t.nsWhatsapp,
          _p.whatsapp,
          (v) => setState(() => _p = _p.copyWith(whatsapp: v)),
        ),
        Text(t.nsEmailSection, style: AppTextStyles.section),
        _switch(
          t.nsLowStockEmail,
          _p.lowStockEmail,
          (v) => setState(() => _p = _p.copyWith(lowStockEmail: v)),
        ),
        AppTextField(
          label: t.nsManagerEmail,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          enabled: !_saving,
          errorText: _showErrors && !_emailOk ? t.fieldEmailInvalid : null,
          onChanged: (_) => setState(() {}),
        ),
        OutlinedButton(
          onPressed: _saving ? null : _reset,
          child: Text(t.settingsResetDefaults),
        ),
      ],
    );
  }
}
