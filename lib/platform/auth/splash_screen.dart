import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Shown while the saved session is being read from the phone.
/// The router moves on by itself (login or home).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.plum,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).appName,
              style: AppTextStyles.display.copyWith(color: AppColors.surface),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: AppColors.petal),
          ],
        ),
      ),
    );
  }
}
