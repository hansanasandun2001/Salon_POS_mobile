import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/l10n/language_switcher.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/account/presentation/delete_account_dialog.dart';
import 'package:pos/platform/auth/data/auth_api.dart';
import 'package:pos/platform/auth/data/auth_repository.dart';
import 'package:pos/platform/profile/biometric_tile.dart';
import 'package:pos/platform/shell/role_label.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';
import 'package:pos/platform/sync/logout_guard.dart';

/// `/auth/me` memberships = the user's businesses.
final _meProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(authApiProvider).me(),
);

/// Profile page: who am I, my businesses (switch), language, logout.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final me = ref.watch(_meProvider).value;
    final memberships = [
      for (final m in (me?['memberships'] as List?) ?? const [])
        if (m is Map<String, dynamic> && m['is_active'] != false) m,
    ];

    Future<void> switchTo(Map<String, dynamic> m) async {
      final name = '${m['salon_name'] ?? ''}';
      final ok = await confirmDialog(
        context,
        title: t.profileSwitchTitle,
        message: t.profileSwitchMessage(name),
        confirmLabel: t.profileSwitch,
        danger: false,
      );
      if (!ok) return;
      try {
        await ref
            .read(authRepositoryProvider)
            .switchBusiness('${m['salon_id']}');
        ref.invalidate(_meProvider);
        if (context.mounted) context.go('/');
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> logout() async {
      if (!await allowLogoutWithUnsent(context, ref)) return;
      if (!context.mounted) return;
      if (await confirmDialog(
        context,
        title: t.logout,
        message: t.profileLogoutConfirm,
        confirmLabel: t.logout,
      )) {
        await ref.read(sessionProvider.notifier).signOut();
      }
    }

    Future<void> deleteAccount() async {
      final messenger = ScaffoldMessenger.of(context);
      if (!await showDeleteAccountDialog(context)) return;
      // Server confirmed: wipe tokens + local data like a logout.
      await ref.read(sessionProvider.notifier).signOut();
      messenger.showSnackBar(SnackBar(content: Text(t.accountDeleteDone)));
    }

    return Scaffold(
      appBar: ShellHeaderBar(
        title: t.navProfile,
        subtitle: session?.businessName,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          if (session != null) ...[
            DisplayRow(label: t.profileName, value: displayName(session)),
            if (session.userEmail.isNotEmpty)
              DisplayRow(label: t.profileEmail, value: session.userEmail),
            DisplayRow(
              label: t.profileRole,
              value: roleLabel(session).isEmpty ? '-' : roleLabel(session),
            ),
            DisplayRow(label: t.profileBusiness, value: session.businessName),
          ],
          if (memberships.length > 1) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(t.profileBusinesses, style: AppTextStyles.section),
            const SizedBox(height: AppSpacing.md),
            for (final m in memberships) ...[
              ListRowCard(
                title: '${m['salon_name'] ?? ''}',
                subtitle: '${m['role_name'] ?? ''}',
                trailing: '${m['salon_id']}' == session?.businessId
                    ? StatusChip(
                        label: t.profileCurrent,
                        kind: StatusKind.success,
                      )
                    : null,
                onTap: '${m['salon_id']}' == session?.businessId
                    ? null
                    : () => switchTo(m),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(t.language, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          const LanguageSwitcher(),
          const SizedBox(height: AppSpacing.md),
          const BiometricTile(),
          const SizedBox(height: AppSpacing.sectionGap),
          if (Env.devTools) ...[
            AppButton(
              label: 'DEV: widget gallery',
              variant: AppButtonVariant.text,
              onPressed: () => context.push(AppPaths.devGallery),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppButton(
            label: t.logout,
            variant: AppButtonVariant.secondary,
            onPressed: logout,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Google Play: in-app account deletion for apps with accounts.
          TextButton.icon(
            onPressed: deleteAccount,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
              minimumSize: const Size.fromHeight(AppSizes.touchTarget),
            ),
            icon: const Icon(Icons.delete_forever_outlined),
            label: Text(t.accountDeleteButton),
          ),
          if (ref.watch(_meProvider).hasError)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                t.profileLoadFailed,
                style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
              ),
            ),
        ],
      ),
    );
  }
}
