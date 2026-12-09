import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/app_password_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/otp_code_field.dart';
import 'package:pos/core/widgets/slow_server_hint.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/data/password_reset_repository.dart';

enum _Step { email, code, password }

/// Forgot password: e-mail → 6-digit code (resend after the cooldown) →
/// new password. Like the web OTP reset modal. Back (app bar or Android)
/// goes to the previous step; on success the page pops the e-mail so the
/// login screen can fill it in.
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
  String? _serverError;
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

  /// Runs a server call; its error is shown above the button (the backend
  /// text, e.g. "Invalid or expired code").
  Future<void> _run(Future<void> Function() job) async {
    setState(() {
      _busy = true;
      _serverError = null;
    });
    try {
      await job();
    } catch (e) {
      if (mounted) setState(() => _serverError = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _goTo(_Step s) => setState(() {
    _step = s;
    _showErrors = false;
    _serverError = null;
  });

  void _back() {
    switch (_step) {
      case _Step.email:
        Navigator.of(context).pop();
      case _Step.code:
        _code.clear();
        _goTo(_Step.email);
      case _Step.password:
        _goTo(_Step.code);
    }
  }

  bool get _passOk => Validators.password(_pass.text);
  bool get _matchOk => _pass.text == _pass2.text;

  Future<void> _next() async {
    setState(() => _showErrors = true);
    final email = _email.text.trim();
    switch (_step) {
      case _Step.email:
        if (!Validators.email(email)) return;
        await _run(() async {
          final s = await _repo.initiate(email);
          _sent = s;
          _code.clear();
          _startCooldown(s.cooldownSeconds);
          _goTo(_Step.code);
        });
      case _Step.code:
        if (_code.text.length != 6) return;
        await _run(() async {
          _token = await _repo.verify(_sent!.sessionId, email, _code.text);
          _goTo(_Step.password);
        });
      case _Step.password:
        if (!_passOk || !_matchOk) return;
        await _run(() async {
          await _repo.confirm(_token, email, _pass.text);
          if (mounted) Navigator.of(context).pop(email);
        });
    }
  }

  Future<void> _resend() => _run(() async {
    final s = await _repo.resend(_sent!.sessionId, _email.text.trim());
    // Resend answers without masked_email: keep the old one (the screen
    // said "sent to ." on the live server, 2026-12-09), and the old session.
    _sent = ResetCodeSent(
      sessionId: s.sessionId.isNotEmpty ? s.sessionId : _sent!.sessionId,
      maskedEmail: s.maskedEmail.isNotEmpty
          ? s.maskedEmail
          : _sent!.maskedEmail,
      cooldownSeconds: s.cooldownSeconds,
    );
    _code.clear();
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
        autofillHints: const [AutofillHints.email],
        enabled: !_busy,
        onChanged: (_) => setState(() {}),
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
      OtpCodeField(
        controller: _code,
        enabled: !_busy,
        semanticLabel: t.resetCode,
        onCompleted: (_) => _next(),
        errorText: _showErrors && _code.text.length != 6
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
      AppPasswordField(
        label: t.resetNewPassword,
        controller: _pass,
        isNewPassword: true,
        enabled: !_busy,
        onChanged: (_) => setState(() {}),
        errorText: _showErrors && !_passOk ? t.passwordTooShort : null,
      ),
      AppPasswordField(
        label: t.resetConfirmPassword,
        controller: _pass2,
        isNewPassword: true,
        enabled: !_busy,
        onChanged: (_) => setState(() {}),
        errorText: _showErrors && !_matchOk ? t.resetPasswordMismatch : null,
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PopScope(
      canPop: _step == _Step.email && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _back();
      },
      child: Scaffold(
        appBar: AppHeaderBar(
          title: t.resetTitle,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _busy ? null : _back,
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
            if (_serverError != null) ...[
              Text(
                _serverError!,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AppButton(
              label: _step == _Step.password ? t.resetSave : t.resetContinue,
              isLoading: _busy,
              onPressed: _busy ? null : _next,
            ),
            // OTP e-mails take 16-40 s on the live server.
            SlowServerHint(waiting: _busy, message: t.serverSlowWait),
          ],
        ),
      ),
    );
  }
}
