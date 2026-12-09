import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:url_launcher/url_launcher.dart';

/// Referrals & Rewards (WEB_REFERENCE §3.8.6): Share Your Code (copy +
/// WhatsApp invite), stats, how it works, referred salons history.
/// The web hides the invite-link box (C13), so the app does too.
class ReferralsPage extends ConsumerWidget {
  const ReferralsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppHeaderBar(
        title: t.settingsReferrals,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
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
            data: (r) => RefreshIndicator(
              onRefresh: () async => ref.refresh(referralsProvider.future),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  _ShareCard(info: r),
                  const SizedBox(height: AppSpacing.md),
                  StatStrip(
                    boxes: [
                      StatBox(t.refTotal, '${r.total}'),
                      StatBox(t.refSuccessful, '${r.successful}'),
                      StatBox(
                        t.refRewards,
                        r.rewardBalance.isNotEmpty
                            ? r.rewardBalance
                            : '${r.freeMonths}',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  Text(t.refHowTitle, style: AppTextStyles.section),
                  const SizedBox(height: AppSpacing.sm),
                  for (final (i, s) in [
                    (t.refStep1, t.refStep1Body),
                    (t.refStep2, t.refStep2Body),
                    (t.refStep3, t.refStep3Body),
                  ].indexed)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.petal,
                        foregroundColor: AppColors.onPetal,
                        child: Text('${i + 1}'),
                      ),
                      title: Text(s.$1),
                      subtitle: Text(s.$2),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  Text(t.refHistory, style: AppTextStyles.section),
                  const SizedBox(height: AppSpacing.sm),
                  if (r.recent.isEmpty)
                    EmptyView(
                      icon: Icons.group_add_outlined,
                      title: t.refNoneYet,
                    )
                  else
                    for (final x in r.recent)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(x.name, style: AppTextStyles.body),
                              Text(
                                [
                                  x.email,
                                  x.date,
                                  x.status,
                                  x.reward,
                                ].where((e) => e.isNotEmpty).join(' · '),
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.info});
  final ReferralInfo info;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final message = t.refInviteText(info.code, info.link);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.refShareTitle, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.sm),
          SelectableText(
            info.code.isEmpty ? '-' : info.code,
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(
              color: AppColors.rose,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: info.code.isEmpty
                    ? null
                    : () async {
                        await Clipboard.setData(ClipboardData(text: info.code));
                        if (context.mounted) {
                          AppSnack.success(context, t.refCopied);
                        }
                      },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(t.refCopy),
              ),
              FilledButton.icon(
                onPressed: info.code.isEmpty
                    ? null
                    : () => launchUrl(
                        Uri.parse(
                          'https://wa.me/?text=${Uri.encodeComponent(message)}',
                        ),
                        mode: LaunchMode.externalApplication,
                      ),
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: Text(t.refWhatsApp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
