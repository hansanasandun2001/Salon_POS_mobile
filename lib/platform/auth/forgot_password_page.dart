import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/data/password_reset_repository.dart';

enum _Step { email, code, password }

/// Forgot password: e-mail → 6-digit code (resend after the cooldown) →
/// new password. Then back to login. Like the web OTP reset modal.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key, this.email = ''});
  final String email;

  @override
  ConsumerState<ForgotPasswordPage> createState() => _State();
}

class _State extends ConsumerState<ForgotPasswordPage> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  _Step _step = _Step.email;
  ResetCodeSent? _sent;
  String _token = '';
  bool _busy = false;
  bool _showErrors = false;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [_email, _code, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  PasswordResetRepository get _repo =>
      ref.read(passwordResetRepositoryProvider);

  void _startCooldown(int s) {
    _timer?.cancel();
    setState(() => _wait = s);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _wait <= 1) t.cancel();
      if (mounted) setState(() => _wait = _wait > 0 ? _wait - 1 : 0);
    });
  }

  Future<void> _run(Future<void> Function() job) async {
    setState(() => _busy = true);
    try {
      await job();
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _next() async {
    final t = AppLocalizations.of(context);
    setState(() => _showErrors = true);
    final email = _email.text.trim();
    switch (_step) {
      case _Step.email:
        if (!Validators.email(email)) return;
        await _run(() async {
          final s = await _repo.initiate(email);
          _sent = s;
          _startCooldown(s.cooldownSeconds);
          setState(() {
            _step = _Step.code;
            _showErrors = false;
          });
        });
      case _Step.code:
        if (_code.text.trim().length != 6) return;
        await _run(() async {
          _token = await _repo.verify(
            _sent!.sessionId,
            email,
            _code.text.trim(),
          );
          setState(() {
            _step = _Step.password;
            _showErrors = false;
          });
        });
      case _Step.password:
        if (_pass.text.length < 8 || _pass.text != _pass2.text) return;
        await _run(() async {
          await _repo.confirm(_token, email, _pass.text);
          if (!mounted) return;
          AppSnack.success(context, t.resetDone);
          Navigator.of(context).pop();
        });
    }
  }

  Future<void> _resend() => _run(() async {
    final s = await _repo.resend(_sent!.sessionId, _email.text.trim());
    _sent = s;
    _startCooldown(s.cooldownSeconds);
    if (mounted) {
      AppSnack.success(context, AppLocalizations.of(context).resetResent);
    }
  });

  List<Widget> _fields(AppLocalizations t) => switch (_step) {
    _Step.email => [
      Text(t.resetEmailHint, style: AppTextStyles.bodySmall),
      AppTextField(
        label: t.loginEmail,
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        enabled: !_busy,
        errorText: _showErrors && !Validators.email(_email.text)
            ? t.fieldEmailInvalid
            : null,
      ),
    ],
    _Step.code => [
      Text(
        t.resetCodeHint(_sent?.maskedEmail ?? ''),
        style: AppTextStyles.bodySmall,
      ),
      AppTextField(
        label: t.resetCode,
        controller: _code,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        enabled: !_busy,
        errorText: _showErrors && _code.text.trim().length != 6
            ? t.resetCodeInvalid
            : null,
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _busy || _wait > 0 ? null : _resend,
          child: Text(_wait > 0 ? t.resetResendIn('$_wait') : t.resetResend),
        ),
      ),
    ],
    _Step.password => [
      AppTextField(
        label: t.resetNewPassword,
        controller: _pass,
        obscureText: true,
        enabled: !_busy,
        errorText: _showErrors && _pass.text.length < 8
            ? t.resetPasswordShort
            : null,
      ),
      AppTextField(
        label: t.resetConfirmPassword,
        controller: _pass2,
        obscureText: true,
        enabled: !_busy,
        errorText: _showErrors && _pass.text != _pass2.text
            ? t.resetPasswordMismatch
            : null,
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppHeaderBar(
        title: t.resetTitle,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(
            t.resetStep('${_step.index + 1}'),
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final f in _fields(t)) ...[
            f,
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            label: _step == _Step.password ? t.resetSave : t.resetContinue,
            isLoading: _busy,
            onPressed: _busy ? null : _next,
          ),
        ],
      ),
    );
  }
}
