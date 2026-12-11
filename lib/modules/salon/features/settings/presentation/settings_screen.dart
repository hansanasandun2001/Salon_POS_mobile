import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/l10n/language_switcher.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/theme/theme_mode_provider.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';
import 'package:pos/modules/salon/features/settings/presentation/categories_hub_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/general_settings_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/layout_settings_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/notification_settings_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/referrals_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/security_settings_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/shared_web_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/staff_settings_page.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/core/printing/printer_settings.dart';
import 'package:pos/platform/printer/printer_settings_page.dart';
import 'package:pos/platform/profile/appearance_page.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Settings hub = the 7 web Settings cards (same order, titles and
/// descriptions, WEB_REFERENCE §3.8) for people with `manageStaff`, then the
/// app-only "This phone" part for EVERYONE: Security, Appearance, Language.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final canManage = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.staffManage);
    final staffSettingsOk = ref.watch(
      planAllowsProvider(PlanFeature.staffSettings),
    );
    final mode = ref.watch(themeModeProvider);
    final printer = ref.watch(printerSettingsProvider).value;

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
          if (canManage) ...[
            row(
              Icons.storefront_outlined,
              t.settingsGeneral,
              t.settingsGeneralSub,
              const GeneralSettingsPage(),
            ),
            if (staffSettingsOk)
              row(
                Icons.admin_panel_settings_outlined,
                t.settingsStaff,
                t.settingsStaffSub,
                const StaffSettingsPage(),
              ),
            row(
              Icons.receipt_long_outlined,
              t.settingsLayout,
              t.settingsLayoutSub,
              const LayoutSettingsPage(),
            ),
            row(
              Icons.notifications_active_outlined,
              t.settingsNotifications,
              t.settingsNotificationsSub,
              const NotificationSettingsPage(),
            ),
            row(
              Icons.category_outlined,
              t.settingsCategories,
              t.settingsCategoriesSub,
              const CategoriesHubPage(),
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
              const PlanGate(
                feature: PlanFeature.sharedWeb,
                pushed: true,
                child: SharedWebPage(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            t.settingsAppOnly,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.sm),
          row(
            Icons.lock_outline_rounded,
            t.settingsSecurity,
            t.settingsSecuritySub,
            const SecuritySettingsPage(),
          ),
          row(Icons.palette_outlined, t.settingsAppearance, switch (mode) {
            ThemeMode.light => t.themeLight,
            ThemeMode.dark => t.themeDark,
            ThemeMode.system => t.themeSystem,
          }, const AppearancePage()),
          row(
            Icons.print_outlined,
            t.printerTitle,
            printer?.hasPrinter ?? false ? printer!.name : t.printerSub,
            const PrinterSettingsPage(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(t.language, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          const LanguageSwitcher(),
        ],
      ),
    );
  }
}
