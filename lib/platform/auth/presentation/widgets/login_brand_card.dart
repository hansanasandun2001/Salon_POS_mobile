import 'package:flutter/material.dart';
import 'package:pos/core/widgets/brand_logo.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Plum card with the Salora logo (docs/design/01-account-access.png).
class LoginBrandCard extends StatelessWidget {
  const LoginBrandCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.hero),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.plum, AppColors.rose],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLogo(height: 72),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppLocalizations.of(context).brandTagline,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.onBrand),
          ),
        ],
      ),
    );
  }
}
