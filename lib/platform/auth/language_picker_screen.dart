import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/presentation/widgets/login_brand_card.dart';

/// First run only: pick English / සිංහල / தமிழ். After the choice the router
/// moves to login (the choice is saved, so this never shows again).
class LanguagePickerScreen extends ConsumerWidget {
  const LanguagePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void pick(String code) =>
        ref.read(localeProvider.notifier).setLocale(Locale(code));
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LoginBrandCard(),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.languagePickerTitle, style: AppTextStyles.display),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.languagePickerSubtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.languageEnglish,
                onPressed: () => pick('en'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.languageSinhala,
                onPressed: () => pick('si'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(label: l10n.languageTamil, onPressed: () => pick('ta')),
            ],
          ),
        ),
      ),
    );
  }
}
