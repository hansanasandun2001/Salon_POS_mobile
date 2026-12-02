import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_password_field.dart';
import 'package:pos/core/widgets/app_phone_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';
import 'package:pos/platform/auth/register/data/register_repository.dart';
import 'package:pos/platform/auth/register/presentation/register_draft.dart';

/// Step 1 "Owner Details" (web step1-owner-details.tsx). Validates, then
/// calls [onSubmit]. The referral code is checked live from 3 characters.
class RegisterOwnerStep extends ConsumerStatefulWidget {
  const RegisterOwnerStep({
    super.key,
    required this.draft,
    required this.busy,
    required this.onSubmit,
    required this.onSignIn,
  });

  final RegisterDraft draft;
  final bool busy;
  final VoidCallback onSubmit;
  final VoidCallback onSignIn;

  /// Validation of step 1 (also used by the tests).
  static RegisterOwnerErrors validate(RegisterDraft d) => RegisterOwnerErrors(
    name: d.fullName.text.trim().length < 2,
    email: !Validators.email(d.email.text),
    phone: !AppPhoneField.isOk(d.phone.text),
    password: !Validators.password(d.password.text),
    match: d.password.text != d.password2.text,
    terms: !d.agreed,
  );

  @override
  ConsumerState<RegisterOwnerStep> createState() => _State();
}

class RegisterOwnerErrors {
  const RegisterOwnerErrors({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.match,
    required this.terms,
  });
  final bool name, email, phone, password, match, terms;
  bool get any => name || email || phone || password || match || terms;
}

class _State extends ConsumerState<RegisterOwnerStep> {
  bool _showErrors = false;
  Timer? _debounce;
  bool _checking = false;
  ReferralCheck? _ref;

  RegisterDraft get d => widget.draft;

  @override
  void initState() {
    super.initState();
    if (d.referral.text.trim().length >= 3) _checkReferral();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onReferral(String v) {
    _debounce?.cancel();
    setState(() => _ref = null);
    if (v.trim().length < 3) return;
    _debounce = Timer(const Duration(milliseconds: 500), _checkReferral);
  }

  Future<void> _checkReferral() async {
    final code = d.referral.text.trim();
    if (code.length < 3) return;
    setState(() => _checking = true);
    ReferralCheck res;
    try {
      res = await ref.read(registerRepositoryProvider).validateReferral(code);
    } catch (_) {
      res = ReferralCheck(valid: false, code: code);
    }
    if (!mounted ||
        d.referral.text.trim().toUpperCase() != res.code.toUpperCase()) {
      if (mounted) setState(() => _checking = false);
      return;
    }
    setState(() {
      _checking = false;
      _ref = res;
    });
  }

  void _submit() {
    setState(() => _showErrors = true);
    if (RegisterOwnerStep.validate(d).any) return;
    FocusScope.of(context).unfocus();
    widget.onSubmit();
  }

  Widget _referralInfo(AppLocalizations t) {
    final r = _ref;
    if (_checking) {
      return Text(t.registerReferralChecking, style: AppTextStyles.label);
    }
    if (r == null) return const SizedBox.shrink();
    if (r.valid) {
      return InfoBanner(
        kind: BannerKind.success,
        message:
            '${t.registerReferredBy(r.referrerName ?? t.registerPartnerSalon)}\n'
            '${r.rewardHint ?? t.registerReferralBonus}',
      );
    }
    return Text(
      r.message.isNotEmpty ? r.message : t.registerReferralNotFound,
      style: AppTextStyles.label.copyWith(color: AppColors.warning),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final e = RegisterOwnerStep.validate(d);
    final s = _showErrors;
    void redraw(String _) => setState(() {});
    const gap = SizedBox(height: AppSpacing.md);
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.registerOwnerTitle, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          Text(
            t.registerOwnerSubtitle,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: '${t.registerFullName} *',
            controller: d.fullName,
            hintText: t.registerFullNameHint,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            enabled: !widget.busy,
            onChanged: redraw,
            errorText: s && e.name ? t.registerFullNameError : null,
          ),
          gap,
          AppTextField(
            label: '${t.registerEmail} *',
            controller: d.email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            enabled: !widget.busy,
            onChanged: redraw,
            errorText: s && e.email ? t.fieldEmailInvalid : null,
          ),
          gap,
          AppPhoneField(
            label: '${t.registerMobile} *',
            controller: d.phone,
            showErrors: s,
            enabled: !widget.busy,
            onChanged: redraw,
            textInputAction: TextInputAction.next,
          ),
          gap,
          AppPasswordField(
            label: '${t.loginPassword} *',
            controller: d.password,
            isNewPassword: true,
            enabled: !widget.busy,
            onChanged: redraw,
            textInputAction: TextInputAction.next,
            errorText: s && e.password ? t.passwordTooShort : null,
          ),
          gap,
          AppPasswordField(
            label: '${t.registerConfirmPassword} *',
            controller: d.password2,
            isNewPassword: true,
            enabled: !widget.busy,
            onChanged: redraw,
            errorText: s && e.match ? t.resetPasswordMismatch : null,
          ),
          gap,
          AppTextField(
            label: '${t.registerReferral} (${t.commonOptional})',
            controller: d.referral,
            hintText: t.registerReferralHint,
            enabled: !widget.busy,
            inputFormatters: [
              LengthLimitingTextInputFormatter(30),
              _UpperCase(),
            ],
            onChanged: _onReferral,
            suffixIcon: _ref?.valid == true
                ? Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    semanticLabel: t.registerReferralBonus,
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.xs),
          _referralInfo(t),
          gap,
          CheckboxListTile(
            value: d.agreed,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: widget.busy
                ? null
                : (v) => setState(() => d.agreed = v ?? false),
            title: Text(t.registerTerms, style: AppTextStyles.bodySmall),
            subtitle: s && e.terms
                ? Text(
                    t.registerTermsError,
                    style: AppTextStyles.label.copyWith(color: AppColors.error),
                  )
                : null,
          ),
          gap,
          AppButton(
            label: widget.busy
                ? t.registerSendingCode
                : t.registerContinueVerify,
            isLoading: widget.busy,
            onPressed: widget.busy ? null : _submit,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(t.registerHaveAccount, style: AppTextStyles.bodySmall),
              TextButton(
                onPressed: widget.busy ? null : widget.onSignIn,
                child: Text(t.registerSignIn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) =>
      n.copyWith(text: n.text.toUpperCase());
}
