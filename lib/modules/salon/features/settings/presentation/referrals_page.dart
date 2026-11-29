import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:share_plus/share_plus.dart';

/// Referral code, share link and recent referrals.
class ReferralsPage extends ConsumerWidget {
  const ReferralsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppHeaderBar(
        title: t.settingsReferrals,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ref
          .watch(referralsProvider)
          .when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: errorText(context, e),
              retryLabel: t.retry,
              onRetry: () => ref.invalidate(referralsProvider),
            ),
            data: (r) => ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                DisplayRow(label: t.referralCode, value: r.code),
                DisplayRow(label: t.referralTotal, value: '${r.total}'),
                DisplayRow(
                  label: t.referralSuccessful,
                  value: '${r.successful}',
                ),
                DisplayRow(
                  label: t.referralFreeMonths,
                  value: '${r.freeMonths}',
                ),
                if (r.link.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: t.referralShare,
                    onPressed: () =>
                        SharePlus.instance.share(ShareParams(text: r.link)),
                  ),
                ],
                if (r.recent.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sectionGap),
                  Text(t.referralRecent, style: AppTextStyles.section),
                  const SizedBox(height: AppSpacing.md),
                  for (final x in r.recent) ...[
                    ListRowCard(
                      title: x.name,
                      subtitle: x.date,
                      showChevron: false,
                      trailing: Text(
                        x.status,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ],
            ),
          ),
    );
  }
}
