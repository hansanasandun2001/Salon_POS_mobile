import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/app_lock.dart';
import 'package:pos/core/auth/biometric_service.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/platform/secure_screen.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Shown instead of the app while it is locked (biometric login on).
/// Fingerprint / face opens it; "Use password" logs out so the normal login
/// screen appears. The stored refresh token keeps the session alive.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // No screenshots / Recents preview of the locked app.
    SecureScreen.set(true);
    // Ask straight away, like every banking app.
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    SecureScreen.set(false);
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_busy) return;
    final reason = AppLocalizations.of(context).bioReasonUnlock;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final bio = ref.read(biometricServiceProvider);
    final ok = await bio.isAvailable() && await bio.authenticate(reason);
    if (!mounted) return;
    if (ok) {
      ref.read(appLockProvider.notifier).unlock();
    } else {
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  Future<void> _usePassword() => ref.read(sessionProvider.notifier).signOut();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.fingerprint_rounded, size: 72, color: AppColors.rose),
              const SizedBox(height: AppSpacing.lg),
              Text(
                t.unlockTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _failed ? t.unlockFailed : t.unlockSubtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: _failed ? AppColors.error : AppColors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: t.unlockButton,
                isLoading: _busy,
                onPressed: _busy ? null : _unlock,
              ),
              const SizedBox(height: AppSpacing.sm),
              // Always usable: the way out when the finger is not accepted.
              AppButton(
                label: t.unlockUsePassword,
                variant: AppButtonVariant.text,
                onPressed: _usePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
