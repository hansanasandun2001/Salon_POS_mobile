import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_expired_notice.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/validators.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_password_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/forgot_password_page.dart';
import 'package:pos/platform/auth/register/presentation/register_flow_page.dart';
import 'package:pos/platform/auth/presentation/login_controller.dart';
import 'package:pos/platform/auth/presentation/login_lock.dart';
import 'package:pos/platform/auth/presentation/widgets/login_brand_card.dart';
import 'package:pos/platform/auth/presentation/widgets/login_dev_tools.dart';

/// Email + password login (owner and staff use the same form).
/// Layout follows docs/design/01-account-access.png.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _showErrors = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// Spaces are never part of an e-mail (paste / autofill can add them).
  void _trimEmail() {
    final trimmed = _email.text.trim();
    if (trimmed != _email.text) _email.text = trimmed;
  }

  void _submit() {
    // Locked after too many attempts: the button is disabled, and so is the
    // keyboard's Done key.
    if (ref.read(loginLockProvider) != null) return;
    _trimEmail();
    setState(() => _showErrors = true);
    if (_email.text.trim().isEmpty ||
        !Validators.email(_email.text) ||
        _password.text.isEmpty) {
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(sessionExpiredNoticeProvider.notifier).clear();
    ref
        .read(loginControllerProvider.notifier)
        .submit(_email.text, _password.text);
  }

  /// After a successful reset the page pops the e-mail: fill it in here.
  Future<void> _forgot() async {
    final email = await pushPage<String>(
      context,
      ForgotPasswordPage(email: _email.text.trim()),
    );
    if (email == null || !mounted) return;
    setState(() {
      _email.text = email;
      _password.clear();
      _showErrors = false;
    });
    AppSnack.success(context, AppLocalizations.of(context).resetDone);
  }

  /// In-app 4-step sign-up (it falls back to the web page by itself when
  /// the server has no sign-up endpoint).
  void _register() => pushPage<void>(context, const RegisterFlowPage());

  String? _requiredError(String text, AppLocalizations l10n) =>
      _showErrors && text.trim().isEmpty ? l10n.loginFieldRequired : null;

  /// "Too many attempts. Try again in 4:09 minutes" (under a minute: seconds).
  String _lockText(Duration left, AppLocalizations l10n) =>
      lockSecondsLeft(left) < 60
      ? l10n.loginLockedSeconds('${lockSecondsLeft(left)}')
      : l10n.loginLockedMinutes(lockMinutesText(left));

  /// Same messages as the web login (WEB_REFERENCE §0).
  String _errorText(Object error, AppLocalizations l10n) {
    if (error is ApiException) {
      if (error.type == ApiErrorType.timeout) return l10n.errorTimeout;
      if (error.isOffline) return l10n.loginOffline;
      if (error.type == ApiErrorType.server) return l10n.loginServerError;
      if (error.type == ApiErrorType.forbidden) return l10n.loginForbidden;
      if (error.type == ApiErrorType.unauthorized ||
          error.type == ApiErrorType.validation) {
        return l10n.loginInvalidCredentials;
      }
    }
    return l10n.loginFailed;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final login = ref.watch(loginControllerProvider);
    final expired = ref.watch(sessionExpiredNoticeProvider);
    final locked = ref.watch(loginLockProvider);
    // When the lock ends, the old "too many attempts" text goes away.
    ref.listen(loginLockProvider, (prev, next) {
      if (prev != null && next == null) {
        ref.read(loginControllerProvider.notifier).reset();
      }
    });
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          // One autofill group: the phone fills e-mail + password together.
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LoginBrandCard(),
                const SizedBox(height: AppSpacing.xl),
                Text(l10n.loginWelcome, style: AppTextStyles.display),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.loginSubtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                if (expired) ...[
                  InfoBanner(
                    message: l10n.sessionExpired,
                    kind: BannerKind.warning,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppTextField(
                  label: l10n.loginEmail,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) {
                    _trimEmail();
                    _passwordFocus.requestFocus();
                  },
                  enabled: !login.isLoading,
                  errorText:
                      _requiredError(_email.text, l10n) ??
                      (_showErrors && !Validators.email(_email.text)
                          ? l10n.fieldEmailInvalid
                          : null),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPasswordField(
                  label: l10n.loginPassword,
                  controller: _password,
                  focusNode: _passwordFocus,
                  textInputAction: TextInputAction.done,
                  enabled: !login.isLoading,
                  errorText: _requiredError(_password.text, l10n),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppButton(
                    label: l10n.loginForgot,
                    variant: AppButtonVariant.text,
                    onPressed: _forgot,
                  ),
                ),
                if (locked != null) ...[
                  Text(
                    _lockText(locked, l10n),
                    key: const Key('loginLockText'),
                    style: AppTextStyles.label.copyWith(color: AppColors.error),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ] else if (login.hasError) ...[
                  Text(
                    _errorText(login.error!, l10n),
                    style: AppTextStyles.label.copyWith(color: AppColors.error),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppButton(
                  label: l10n.loginButton,
                  isLoading: login.isLoading,
                  // Disabled while locked (the countdown above shows why).
                  onPressed: locked != null ? null : _submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.loginCreateAccount,
                  variant: AppButtonVariant.secondary,
                  onPressed: _register,
                ),
                if (Env.devTools) ...[
                  const SizedBox(height: AppSpacing.xl),
                  const LoginDevTools(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
