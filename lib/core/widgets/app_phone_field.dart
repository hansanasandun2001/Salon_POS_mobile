import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../utils/phone.dart';
import 'app_text_field.dart';

/// Sri Lankan phone input (web `phone.helper.ts` rules): numeric keyboard,
/// digits only, max 10 (with 0) / 9 (without), hint "e.g. 0711415147 or
/// 711415147". Shows the error only when [showErrors] is true.
class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    required this.label,
    required this.controller,
    this.required = true,
    this.showErrors = false,
    this.enabled = true,
    this.onChanged,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final bool required;
  final bool showErrors;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  /// True when the field's value passes the rule.
  static bool isOk(String text, {bool required = true}) =>
      sriLankanPhoneError(text, required: required) == null;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final err = showErrors
        ? sriLankanPhoneError(controller.text, required: required)
        : null;
    return AppTextField(
      label: label,
      controller: controller,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: const [SriLankanPhoneFormatter()],
      hintText: t.phoneHint,
      enabled: enabled,
      textInputAction: textInputAction,
      onChanged: onChanged,
      errorText: switch (err) {
        PhoneError.required => t.phoneRequired,
        PhoneError.invalid => t.phoneInvalid,
        null => null,
      },
    );
  }
}
