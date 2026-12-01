import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:pos/modules/salon/features/settings/presentation/settings_async.dart';

/// Layout Settings: receipt template + what the receipt shows
/// (WEB_REFERENCE §3.8.3). Saved on the backend.
class LayoutSettingsPage extends StatelessWidget {
  const LayoutSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsAsync<LayoutSettings>(
    provider: layoutSettingsProvider,
    title: AppLocalizations.of(context).settingsLayout,
    builder: (s) => _Form(initial: s),
  );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.initial});
  final LayoutSettings initial;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late LayoutSettings _s = widget.initial;
  late final _header = TextEditingController(text: widget.initial.header);
  late final _footer = TextEditingController(text: widget.initial.footer);
  bool _saving = false;

  @override
  void dispose() {
    _header.dispose();
    _footer.dispose();
    super.dispose();
  }

  String _templateName(AppLocalizations t, String v) => switch (v) {
    'thermal' => t.templateThermal,
    'luxury' => t.templateLuxury,
    _ => t.templateModern,
  };

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(settingsRepositoryProvider)
          .saveLayout(
            _s.copyWith(
              header: _header.text.trim(),
              footer: _footer.text.trim(),
            ),
          );
      ref.invalidate(layoutSettingsProvider);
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
    setState(() {
      _s = const LayoutSettings();
      _header.clear();
      _footer.clear();
    });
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
      title: t.settingsLayout,
      saving: _saving,
      onSave: _save,
      saveLabel: t.layoutSave,
      children: [
        Text(t.layoutTemplate, style: AppTextStyles.section),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            for (final v in LayoutSettings.templates)
              ButtonSegment(value: v, label: Text(_templateName(t, v))),
          ],
          selected: {_s.template},
          onSelectionChanged: _saving
              ? null
              : (x) => setState(() => _s = _s.copyWith(template: x.first)),
        ),
        _switch(
          t.layoutCompact,
          _s.compact,
          (v) => setState(() => _s = _s.copyWith(compact: v)),
        ),
        _switch(
          t.layoutShowLogo,
          _s.showLogo,
          (v) => setState(() => _s = _s.copyWith(showLogo: v)),
        ),
        _switch(
          t.layoutShowStylist,
          _s.showStylist,
          (v) => setState(() => _s = _s.copyWith(showStylist: v)),
        ),
        _switch(
          t.layoutShowDuration,
          _s.showDuration,
          (v) => setState(() => _s = _s.copyWith(showDuration: v)),
        ),
        AppTextField(
          label: t.layoutHeader,
          controller: _header,
          enabled: !_saving,
          maxLines: 2,
        ),
        AppTextField(
          label: t.layoutFooter,
          controller: _footer,
          enabled: !_saving,
          maxLines: 2,
        ),
        OutlinedButton(
          onPressed: _saving ? null : _reset,
          child: Text(t.settingsResetDefaults),
        ),
      ],
    );
  }
}
