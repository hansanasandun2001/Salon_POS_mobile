import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_button.dart';

/// Testing helpers. Only built when DEV_TOOLS=true (see Env.devTools).
class LoginDevTools extends ConsumerWidget {
  const LoginDevTools({super.key});

  Future<void> _signIn(WidgetRef ref, UserRole role) {
    return ref
        .read(sessionProvider.notifier)
        .signIn(
          session: Session(
            role: role,
            userId: 'dev',
            userName: 'Dev ${role.name}',
            businessId: 'dev-biz',
            businessName: 'Dev Salon',
            permissions: role == UserRole.staff
                ? const {'accessPosCheckout': true}
                : const {},
          ),
          accessToken: 'dev',
          refreshToken: 'dev',
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: 'DEV: sign in as owner',
          onPressed: () => _signIn(ref, UserRole.owner),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'DEV: sign in as staff (checkout only)',
          variant: AppButtonVariant.secondary,
          onPressed: () => _signIn(ref, UserRole.staff),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'DEV: widget gallery',
          variant: AppButtonVariant.text,
          onPressed: () => context.push(AppPaths.devGallery),
        ),
      ],
    );
  }
}
