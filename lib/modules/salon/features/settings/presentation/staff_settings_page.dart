import 'package:flutter/material.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/presentation/permission_matrix_tab.dart';
import 'package:pos/modules/salon/features/settings/presentation/staff_policies_tab.dart';
import 'package:pos/modules/salon/features/settings/presentation/staff_roles_tab.dart';

/// Staff Settings (WEB_REFERENCE §3.8.2): Staff Roles, Permission Matrix,
/// Login & Shift Policies.
class StaffSettingsPage extends StatelessWidget {
  const StaffSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppHeaderBar(
          title: t.settingsStaff,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: Column(
          children: [
            Material(
              color: Colors.white,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: t.ssRoles),
                  Tab(text: t.ssMatrix),
                  Tab(text: t.ssPolicies),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  StaffRolesTab(),
                  PermissionMatrixTab(),
                  StaffPoliciesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
