import 'package:flutter/material.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/presentation/permission_matrix_tab.dart';
import 'package:pos/modules/salon/features/settings/presentation/staff_policies_tab.dart';
import 'package:pos/modules/salon/features/settings/presentation/staff_roles_tab.dart';
import 'package:pos/modules/salon/features/settings/presentation/widgets/settings_tabs_page.dart';

/// Staff Settings (WEB_REFERENCE §3.8.2): Staff Roles, Permission Matrix,
/// Login & Shift Policies.
class StaffSettingsPage extends StatelessWidget {
  const StaffSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SettingsTabsPage(
      title: t.settingsStaff,
      tabs: [t.ssRoles, t.ssMatrix, t.ssPolicies],
      children: const [
        StaffRolesTab(),
        PermissionMatrixTab(),
        StaffPoliciesTab(),
      ],
    );
  }
}
