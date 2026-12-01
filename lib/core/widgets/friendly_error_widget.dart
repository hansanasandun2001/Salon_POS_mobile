import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Replaces Flutter's grey "release error box" (a blank screen) with a small
/// friendly card. Debug builds keep the red error screen for developers.
/// Call once from `main()`.
void installFriendlyErrorWidget() {
  final debugBuilder = ErrorWidget.builder;
  ErrorWidget.builder = (details) {
    AppLogger.e(
      'Build error',
      error: details.exception,
      stackTrace: details.stack,
    );
    if (kDebugMode) return debugBuilder(details);
    return const FriendlyErrorCard();
  };
}

/// Card shown in place of a widget that failed to build.
class FriendlyErrorCard extends StatelessWidget {
  const FriendlyErrorCard({super.key});

  @override
  Widget build(BuildContext context) {
    // No Localizations may exist above a failed widget: look the text up.
    var title = 'This part could not be shown';
    var body = 'Something went wrong. Go back and try again.';
    try {
      final t = lookupAppLocalizations(ui.PlatformDispatcher.instance.locale);
      title = t.errScreenTitle;
      body = t.errScreenBody;
    } catch (_) {}
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.paper,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 40,
                  color: AppColors.error,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.section.copyWith(color: AppColors.ink),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
