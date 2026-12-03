import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/slow_server_hint.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';
import 'package:pos/platform/auth/register/data/register_repository.dart';
import 'package:pos/platform/auth/register/presentation/register_draft.dart';
import 'package:pos/platform/auth/register/presentation/widgets/register_done_step.dart';
import 'package:pos/platform/auth/register/presentation/widgets/register_otp_step.dart';
import 'package:pos/platform/auth/register/presentation/widgets/register_owner_step.dart';
import 'package:pos/platform/auth/register/presentation/widgets/register_salon_step.dart';
import 'package:pos/platform/auth/register/presentation/widgets/register_step_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

/// In-app "Create a salon account" (web register/index.tsx): 1 owner →
/// 2 code → 3 salon → 4 done. Android back = previous step; leaving step 1
/// with data asks first. Salon is the default POS type; the module's
/// `registrationFields` are added to step 3.
class RegisterFlowPage extends ConsumerStatefulWidget {
  const RegisterFlowPage({
    super.key,
    this.referralCode = '',
    this.posType = 'salon',
  });

  final String referralCode;
  final String posType;

  @override
  ConsumerState<RegisterFlowPage> createState() => _RegisterFlowPageState();
}

class _RegisterFlowPageState extends ConsumerState<RegisterFlowPage> {
  late final RegisterDraft _d = RegisterDraft(
    referral: widget.referralCode,
    fields: moduleFor(widget.posType).registrationFields,
  );
  final _code = TextEditingController();
  final _scroll = ScrollController();
  int _step = 0;
  bool _busy = false;
  String? _error;
  RegisterCodeSent? _sent;
  String _token = '';

  /// Code that produced [_token]: going back to step 2 and on again with
  /// the same code must not verify it twice (the server uses it up).
  String _verifiedCode = '';
  RegisterResult? _result;
  int _wait = 0;
  Timer? _timer;

  RegisterRepository get _repo => ref.read(registerRepositoryProvider);

  @override
  void dispose() {
    _timer?.cancel();
    _d.dispose();
    _code.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() {
      _step = step;
      _error = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _cooldown(int s) {
    _timer?.cancel();
    setState(() => _wait = s);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _wait <= 1) t.cancel();
      if (mounted) setState(() => _wait = _wait > 0 ? _wait - 1 : 0);
    });
  }

  Future<void> _run(Future<void> Function() job) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await job();
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _initiate() => _run(() async {
    try {
      final s = await _repo.initiate(_d.toForm());
      _sent = s;
      _token = '';
      _code.clear();
      _d.prefillSalonContacts();
      _cooldown(s.cooldownSeconds);
      _go(1);
    } on ApiException catch (e) {
      // Sign-up not on this server: fall back to the web page.
      if (e.statusCode == 404 || e.statusCode == 405) {
        await launchUrl(
          Uri.parse(Env.registerUrl),
          mode: LaunchMode.externalApplication,
        );
        return;
      }
      rethrow;
    }
  });

  Future<void> _verify() => _run(() async {
    if (_token.isEmpty || _verifiedCode != _code.text) {
      _token = await _repo.verify(_sent!.sessionId, _d.email.text, _code.text);
      _verifiedCode = _code.text;
    }
    _go(2);
  });

  Future<void> _resend() => _run(() async {
    final s = await _repo.resend(_sent!.sessionId, _d.email.text);
    _sent = RegisterCodeSent(
      sessionId: s.sessionId.isNotEmpty ? s.sessionId : _sent!.sessionId,
      maskedEmail: s.maskedEmail.isNotEmpty
          ? s.maskedEmail
          : _sent!.maskedEmail,
      maskedPhone: s.maskedPhone.isNotEmpty
          ? s.maskedPhone
          : _sent!.maskedPhone,
      cooldownSeconds: s.cooldownSeconds,
    );
    _token = '';
    _code.clear();
    _cooldown(s.cooldownSeconds);
    if (mounted) {
      AppSnack.success(context, AppLocalizations.of(context).resetResent);
    }
  });

  Future<void> _complete() => _run(() async {
    _result = await _repo.complete(_d.toForm(), _token);
    _go(3);
  });

  /// Saves the session; the router then leaves Login and opens Dashboard.
  Future<void> _launch() => _run(() => _repo.signIn(_result!, _d.toForm()));

  Future<void> _back() async {
    if (_busy) return;
    switch (_step) {
      case 0:
        final t = AppLocalizations.of(context);
        final leave =
            !_d.hasInput ||
            await confirmDialog(
              context,
              title: t.registerDiscardTitle,
              message: t.registerDiscardMessage,
              confirmLabel: t.registerDiscard,
            );
        if (leave && mounted) Navigator.of(context).pop();
      case 1:
        _go(0);
      case 2:
        _go(1);
      case _:
        break; // account exists: only "Launch" goes on
    }
  }

  Widget _body() => switch (_step) {
    0 => RegisterOwnerStep(
      draft: _d,
      busy: _busy,
      onSubmit: _initiate,
      onSignIn: () => Navigator.of(context).maybePop(),
    ),
    1 => RegisterOtpStep(
      code: _code,
      maskedEmail: _sent?.maskedEmail ?? '',
      maskedPhone: _sent?.maskedPhone ?? '',
      wait: _wait,
      busy: _busy,
      onVerify: _verify,
      onResend: _resend,
      onEdit: () => _go(0),
    ),
    2 => RegisterSalonStep(
      draft: _d,
      busy: _busy,
      onSubmit: _complete,
      onBack: () => _go(1),
    ),
    _ => RegisterDoneStep(result: _result!, busy: _busy, onLaunch: _launch),
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppHeaderBar(
          title: t.registerTitle,
          leading: _step == 3
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _busy ? null : _back,
                ),
        ),
        body: SafeArea(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              RegisterStepIndicator(step: _step),
              const SizedBox(height: AppSpacing.xl),
              if (_error != null) ...[
                InfoBanner(message: _error!, kind: BannerKind.error),
                const SizedBox(height: AppSpacing.md),
              ],
              _body(),
              // OTP e-mails take 16-40 s on the live server.
              SlowServerHint(waiting: _busy, message: t.serverSlowWait),
            ],
          ),
        ),
      ),
    );
  }
}
