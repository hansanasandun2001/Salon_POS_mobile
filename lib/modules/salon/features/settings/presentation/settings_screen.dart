import 'package:flutter/material.dart';
import 'package:pos/core/l10n/language_switcher.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/presentation/categories_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/general_settings_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/referrals_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/shared_web_page.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Settings hub (needs `manageStaff`, like the web). Staff policies, layout
/// and notification settings are browser-only in the web, so they are not here.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    Widget row(IconData icon, String title, String sub, Widget page) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListRowCard(
        leading: Icon(icon),
        title: title,
        subtitle: sub,
        onTap: () => pushPage<void>(context, page),
      ),
    );

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navSettings),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          row(
            Icons.storefront_outlined,
            t.settingsGeneral,
            t.settingsGeneralSub,
            const GeneralSettingsPage(),
          ),
          row(
            Icons.category_outlined,
            t.categoriesService,
            t.navServices,
            CategoriesPage(
              path: 'services/categories',
              title: t.categoriesService,
            ),
          ),
          row(
            Icons.category_outlined,
            t.categoriesProduct,
            t.navProducts,
            CategoriesPage(
              path: 'products/categories',
              title: t.categoriesProduct,
            ),
          ),
          row(
            Icons.category_outlined,
            t.categoriesExpense,
            t.navExpenses,
            CategoriesPage(
              path: 'ledger/expenses/categories',
              title: t.categoriesExpense,
            ),
          ),
          row(
            Icons.card_giftcard_outlined,
            t.settingsReferrals,
            t.settingsReferralsSub,
            const ReferralsPage(),
          ),
          row(
            Icons.public_rounded,
            t.settingsSharedWeb,
            t.settingsSharedWebSub,
            const SharedWebPage(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(t.language, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          const LanguageSwitcher(),
        ],
      ),
    );
  }
}
