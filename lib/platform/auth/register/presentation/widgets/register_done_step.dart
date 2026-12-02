import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';

/// Step 4 "Complete" (web step4-registration-complete.tsx). The button saves
/// the session; the router then opens the Dashboard by itself.
class RegisterDoneStep extends StatelessWidget {
  const RegisterDoneStep({
    super.key,
    required this.result,
    required this.busy,
    required this.onLaunch,
  });

  final RegisterResult result;
  final bool busy;
  final VoidCallback onLaunch;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.check_circle_rounded, size: 64, color: AppColors.success),
        const SizedBox(height: AppSpacing.md),
        Text(
          t.registerDoneTitle,
          style: AppTextStyles.title,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          t.registerDoneSubtitle(result.salonName),
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Column(
            children: [
              DisplayRow(label: t.registerSalonName, value: result.salonName),
              DisplayRow(
                label: t.registerAdmin,
                value: result.fullName.isNotEmpty
                    ? result.fullName
                    : result.email,
              ),
              DisplayRow(label: t.settingsCurrency, value: result.currency),
            ],
          ),
        ),
        if (result.referralCode.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.registerShareEarn, style: AppTextStyles.section),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${t.registerYourReferral}: ${result.referralCode}',
                        style: AppTextStyles.body,
                      ),
                    ),
                    IconButton(
                      tooltip: t.refCopy,
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: result.referralCode),
                        );
                        AppSnack.success(context, t.refCopied);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: t.registerLaunch,
          isLoading: busy,
          onPressed: busy ? null : onLaunch,
        ),
      ],
    );
  }
}
