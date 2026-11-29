import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/l10n/language_switcher.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Platform "More" tab: who am I, language, logout.
/// (My businesses / add business come in Phase 2.)
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    return Scaffold(
      appBar: ShellHeaderBar(
        title: l10n.navMore,
        subtitle: session?.businessName,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          if (session != null) ...[
            DisplayRow(label: l10n.profileName, value: session.userName),
            DisplayRow(
              label: l10n.profileBusiness,
              value: session.businessName,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text(l10n.language, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          const LanguageSwitcher(),
          const SizedBox(height: AppSpacing.sectionGap),
          if (kDebugMode && Env.devTools) ...[
            AppButton(
              label: 'DEV: widget gallery',
              variant: AppButtonVariant.text,
              onPressed: () => context.push(AppPaths.devGallery),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppButton(
            label: l10n.logout,
            variant: AppButtonVariant.secondary,
            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}
