import 'package:flutter/material.dart';

import 'package:pos/core/firebase/firebase_setup.dart';
import 'package:pos/l10n/app_localizations.dart';

import '../../l10n/language_switcher.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../app_button.dart';
import '../app_card.dart';
import '../app_search_bar.dart';
import '../app_text_field.dart';
import '../dashboard/bar_chart_view.dart';
import '../dashboard/chart_card.dart';
import '../dashboard/gradient_stat_card.dart';
import '../dashboard/period_chip.dart';
import '../dashboard/period_picker_sheet.dart';
import '../dashboard/ranked_progress_list.dart';
import '../display_row.dart';
import '../empty_view.dart';
import '../error_view.dart';
import '../hero_amount_card.dart';
import '../info_banner.dart';
import '../list_row_card.dart';
import '../loading_view.dart';
import '../offline_banner.dart';
import '../segmented_tabs.dart';
import '../status_chip.dart';

/// Developer-only screen that shows every shared widget (debug builds).
/// Texts here are demo texts, not user-facing, so they are not in ARB files.
class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  int _tab = 0;
  String _period = 'This week';

  Widget _section(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Widget gallery')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          // Hidden (dev tools only): proves crash reports reach Crashlytics.
          // Collection is release-only, so use a release build with DEV_TOOLS.
          AppButton(
            label: l10n.devTestCrash,
            variant: AppButtonVariant.text,
            onPressed: () {
              if (!CrashReports.testCrash()) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l10n.devFirebaseOff)));
              }
            },
          ),
          _section(
            'Language',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                const LanguageSwitcher(),
                // These texts come from ARB files: they change with the switch.
                Text(l10n.appName, style: AppTextStyles.title),
                Text(l10n.pendingBills(3), style: AppTextStyles.body),
                Text(l10n.errorGeneric, style: AppTextStyles.body),
                Text(l10n.noAccessTitle, style: AppTextStyles.body),
                Text(l10n.logout, style: AppTextStyles.body),
              ],
            ),
          ),
          _section(
            'Typography',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Display 28', style: AppTextStyles.display),
                Text('Title 22', style: AppTextStyles.title),
                Text('Section 18', style: AppTextStyles.section),
                Text('Body 16', style: AppTextStyles.body),
                Text('Body small 14', style: AppTextStyles.bodySmall),
                Text('Label 12', style: AppTextStyles.label),
                Text('සිංහල අකුරු පරීක්ෂාව', style: AppTextStyles.body),
                Text('தமிழ் எழுத்து சோதனை', style: AppTextStyles.body),
              ],
            ),
          ),
          _section(
            'AppButton',
            Column(
              spacing: AppSpacing.sm,
              children: [
                AppButton(label: 'Primary', onPressed: () {}),
                AppButton(
                  label: 'Secondary',
                  variant: AppButtonVariant.secondary,
                  onPressed: () {},
                ),
                AppButton(
                  label: 'Text button',
                  variant: AppButtonVariant.text,
                  onPressed: () {},
                ),
                const AppButton(label: 'Disabled', onPressed: null),
                AppButton(label: 'Loading', isLoading: true, onPressed: () {}),
                AppButton(
                  label: 'සිංහල දිග අකුරු සහිත බොත්තමක් දෙපේළියකට බිඳෙන්න',
                  icon: Icons.add_rounded,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          _section(
            'AppTextField',
            const Column(
              spacing: AppSpacing.md,
              children: [
                AppTextField(label: 'Email'),
                AppTextField(label: 'Password', obscureText: true),
                AppTextField(label: 'Phone', errorText: 'Enter a valid phone'),
                AppTextField(label: 'Disabled', enabled: false),
              ],
            ),
          ),
          _section(
            'AppCard + DisplayRow',
            const AppCard(
              child: Column(
                children: [
                  DisplayRow(label: 'Customer', value: 'Nimali Perera'),
                  DisplayRow(label: 'Phone', value: '077 123 4567'),
                ],
              ),
            ),
          ),
          _section(
            'ListRowCard + StatusChip',
            Column(
              spacing: AppSpacing.listGap,
              children: [
                ListRowCard(
                  title: 'Hair cut',
                  subtitle: '45 min · Kamal',
                  trailing: const StatusChip(
                    label: 'Confirmed',
                    kind: StatusKind.success,
                  ),
                  onTap: () {},
                ),
                const ListRowCard(
                  title: 'Facial',
                  subtitle: 'No chevron (not tappable)',
                  trailing: StatusChip(
                    label: 'Pending',
                    kind: StatusKind.warning,
                  ),
                ),
                const Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    StatusChip(label: 'Cancelled', kind: StatusKind.error),
                    StatusChip(label: 'Neutral', kind: StatusKind.neutral),
                  ],
                ),
              ],
            ),
          ),
          _section(
            'AppSearchBar + SegmentedTabs',
            Column(
              spacing: AppSpacing.md,
              children: [
                const AppSearchBar(hint: 'Search customers'),
                SegmentedTabs(
                  labels: const ['Today', 'Upcoming', 'All'],
                  selectedIndex: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
              ],
            ),
          ),
          _section(
            'HeroAmountCard',
            const HeroAmountCard(
              label: "Today's sales",
              amount: 'LKR 45,000.00',
              caption: '12 bills',
            ),
          ),
          _section(
            'Dashboard kit',
            Column(
              spacing: AppSpacing.md,
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.15,
                  children: const [
                    GradientStatCard(
                      gradient: AppColors.gradientBlue,
                      icon: Icons.payments_rounded,
                      label: 'Revenue',
                      value: 'LKR 45,000',
                    ),
                    GradientStatCard(
                      gradient: AppColors.gradientOrange,
                      icon: Icons.event_rounded,
                      label: 'Appointments',
                      value: '12',
                    ),
                    GradientStatCard(
                      gradient: AppColors.gradientGreen,
                      icon: Icons.people_rounded,
                      label: 'Customers',
                      value: '8',
                    ),
                    GradientStatCard(
                      gradient: AppColors.gradientRed,
                      icon: Icons.event_busy_rounded,
                      label: 'Cancelled',
                      value: '2',
                    ),
                  ],
                ),
                ChartCard(
                  title: 'Services',
                  trailing: PeriodChip(
                    label: _period,
                    onTap: () async {
                      final r = await PeriodPickerSheet.show<String>(
                        context,
                        title: 'Period',
                        options: const [
                          ('This week', 'This week'),
                          ('This month', 'This month'),
                        ],
                        selected: _period,
                      );
                      if (r != null) setState(() => _period = r);
                    },
                  ),
                  child: const BarChartView(
                    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                    values: [3, 5, 2, 8, 6, 9, 4],
                  ),
                ),
                ChartCard(
                  title: 'Top services',
                  child: RankedProgressList(
                    items: RankedProgressList.fromCounts(const [
                      ('Hair cut', 24),
                      ('Facial', 15),
                      ('සිංහල දිග නමක් ඇති සේවාවක්', 6),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          _section(
            'InfoBanner',
            const Column(
              spacing: AppSpacing.sm,
              children: [
                InfoBanner(message: 'Bill saved.', kind: BannerKind.success),
                InfoBanner(
                  message: 'Saved offline. Will sync later.',
                  kind: BannerKind.warning,
                ),
                InfoBanner(
                  message: 'Payment failed. Try again.',
                  kind: BannerKind.error,
                ),
              ],
            ),
          ),
          _section(
            'OfflineBanner',
            const OfflineBanner(
              message: 'You are offline',
              pendingText: '3 bills waiting',
            ),
          ),
          _section(
            'EmptyView',
            SizedBox(
              height: 260,
              child: EmptyView(
                title: 'No customers yet',
                message: 'Add your first customer to get started.',
                actionLabel: 'Add customer',
                onAction: () {},
              ),
            ),
          ),
          _section(
            'ErrorView',
            SizedBox(
              height: 220,
              child: ErrorView(
                message: 'Could not load data.',
                retryLabel: 'Retry',
                onRetry: () {},
              ),
            ),
          ),
          _section(
            'LoadingView',
            SizedBox(
              height: 220,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.paper),
                child: LoadingView(itemCount: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
