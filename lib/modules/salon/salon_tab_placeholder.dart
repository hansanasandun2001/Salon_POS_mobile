import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Temporary tab screen until the real feature is built (Phase 3).
/// Shows who is logged in (from the backend) so we can see login works.
class SalonTabPlaceholder extends ConsumerWidget {
  const SalonTabPlaceholder({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          if (session != null)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.businessName, style: AppTextStyles.display),
                  const SizedBox(height: AppSpacing.xs),
                  Text(session.userName, style: AppTextStyles.bodySmall),
                  Text(
                    session.userEmail,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: EmptyView(
              icon: Icons.construction_rounded,
              title: AppLocalizations.of(context).comingSoon,
            ),
          ),
        ],
      ),
    );
  }
}
