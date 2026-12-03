import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:pos/modules/salon/features/settings/presentation/permission_labels.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

/// Permission Matrix tab: pick a role, toggle the 15 keys, save with
/// `PUT salon/staff/roles/{id}`.
class PermissionMatrixTab extends ConsumerStatefulWidget {
  const PermissionMatrixTab({super.key});

  @override
  ConsumerState<PermissionMatrixTab> createState() => _State();
}

class _State extends ConsumerState<PermissionMatrixTab> {
  String? _roleKey;
  Map<String, bool> _perms = {};
  bool _saving = false;

  static List<String> get _allKeys => [
    for (final g in SalonPermissions.matrixGroups.values) ...g,
  ];

  void _pick(StaffRole r) => setState(() {
    _roleKey = r.key;
    _perms = {for (final k in _allKeys) k: r.permissions[k] == true};
  });

  void _setAll(bool on) =>
      setState(() => _perms = {for (final k in _allKeys) k: on});

  Future<void> _save(StaffRole r) async {
    setState(() => _saving = true);
    try {
      await ref
          .read(settingsRepositoryProvider)
          .updateRole(r, permissions: _perms);
      ref.invalidate(staffRolesProvider);
      if (mounted) {
        AppSnack.success(context, AppLocalizations.of(context).commonSaved);
      }
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ref
        .watch(staffRolesProvider)
        .when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: errorText(context, e),
            retryLabel: t.retry,
            onRetry: () => ref.invalidate(staffRolesProvider),
          ),
          data: (roles) {
            if (roles.isEmpty) {
              return EmptyView(icon: Icons.badge_outlined, title: t.roleNone);
            }
            final role = roles.where((r) => r.key == _roleKey).firstOrNull;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: role?.key,
                  decoration: InputDecoration(labelText: t.ssPickRole),
                  items: [
                    for (final r in roles)
                      DropdownMenuItem(value: r.key, child: Text(r.label)),
                  ],
                  onChanged: _saving
                      ? null
                      : (k) => _pick(roles.firstWhere((r) => r.key == k)),
                ),
                if (role != null) ...[
                  Row(
                    children: [
                      TextButton(
                        onPressed: _saving ? null : () => _setAll(true),
                        child: Text(t.ssSelectAll),
                      ),
                      TextButton(
                        onPressed: _saving ? null : () => _setAll(false),
                        child: Text(t.ssDeselectAll),
                      ),
                    ],
                  ),
                  for (final g in SalonPermissions.matrixGroups.entries) ...[
                    Text(
                      permissionGroupLabel(t, g.key),
                      style: AppTextStyles.section,
                    ),
                    for (final k in g.value)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(permissionLabel(t, k)),
                        value: _perms[k] == true,
                        onChanged: _saving
                            ? null
                            : (v) => setState(() => _perms = {..._perms, k: v}),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: t.ssSavePermissions,
                    isLoading: _saving,
                    onPressed: _saving ? null : () => _save(role),
                  ),
                ],
              ],
            );
          },
        );
  }
}
