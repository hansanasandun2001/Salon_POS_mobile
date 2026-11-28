import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/l10n/language_switcher.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/l10n/app_localizations.dart';

/// PLACEHOLDER. The real login form comes in Phase 2.
/// In debug builds it has two dev buttons so the shell can be tested.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.loginTitle,
                style: AppTextStyles.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              const LanguageSwitcher(),
              if (kDebugMode) ...[
                const SizedBox(height: AppSpacing.xxl),
                // Dev-only helpers (not shown in release builds).
                AppButton(
                  label: 'DEV: sign in as owner',
                  onPressed: () => _devSignIn(ref, UserRole.owner),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'DEV: sign in as staff (checkout only)',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _devSignIn(ref, UserRole.staff),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'DEV: widget gallery',
                  variant: AppButtonVariant.text,
                  onPressed: () => context.push(AppPaths.devGallery),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _devSignIn(WidgetRef ref, UserRole role) {
    return ref.read(sessionProvider.notifier).signIn(
          session: Session(
            role: role,
            userId: 'dev',
            userName: 'Dev ${role.name}',
            businessId: 'dev-biz',
            businessName: 'Dev Salon',
            permissions: role == UserRole.staff
                ? const {'checkout.create': true}
                : const {},
          ),
          accessToken: 'dev',
          refreshToken: 'dev',
        );
  }
}
