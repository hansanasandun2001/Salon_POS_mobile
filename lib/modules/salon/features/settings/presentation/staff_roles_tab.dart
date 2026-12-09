import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';

/// Staff Roles tab: list, add, edit, delete, active switch.
class StaffRolesTab extends ConsumerWidget {
  const StaffRolesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final repo = ref.read(settingsRepositoryProvider);

    Future<void> run(Future<void> Function() action, String okText) async {
      try {
        await action();
        ref.invalidate(staffRolesProvider);
        if (context.mounted) AppSnack.success(context, okText);
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> edit([StaffRole? role]) async {
      final label = TextEditingController(text: role?.label);
      final desc = TextEditingController(text: role?.description);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(role == null ? t.roleAdd : t.roleEdit),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: label,
                autofocus: true,
                decoration: InputDecoration(labelText: t.roleName),
              ),
              TextField(
                controller: desc,
                decoration: InputDecoration(labelText: t.roleDescription),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.save),
            ),
          ],
        ),
      );
      final name = label.text.trim();
      final d = desc.text.trim();
      label.dispose();
      desc.dispose();
      if (ok != true || name.isEmpty) return;
      await run(
        () => role == null
            ? repo.createRole(label: name, description: d)
            : repo.updateRole(role, label: name, description: d),
        t.commonSaved,
      );
    }

    Future<void> remove(StaffRole r) async {
      if (!requireOnline(context, ref)) return;
      if (!await confirmDialog(context, message: t.roleDeleteConfirm)) return;
      await run(() => repo.deleteRole(r), t.commonDeleted);
    }

    final async = ref.watch(staffRolesProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: OnlineOnlyFab(
        heroTag: 'staff_roles_add',
        onPressed: edit,
        icon: const Icon(Icons.add_rounded),
        label: Text(t.roleAdd),
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: errorText(context, e),
          retryLabel: t.retry,
          onRetry: () => ref.invalidate(staffRolesProvider),
        ),
        data: (roles) => roles.isEmpty
            ? EmptyView(icon: Icons.badge_outlined, title: t.roleNone)
            : RefreshIndicator(
                onRefresh: () async => ref.refresh(staffRolesProvider.future),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.screenPadding,
                    AppSpacing.screenPadding,
                    AppSizes.fabClearance,
                  ),
                  children: [
                    for (final r in roles)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListRowCard(
                          title: r.label,
                          subtitle: [
                            if (r.isBuiltIn) t.roleBuiltIn,
                            t.roleStaffCount('${r.staffCount}'),
                            if (!r.active) t.commonInactive,
                            if (r.description.isNotEmpty) r.description,
                          ].join(' · '),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: r.active,
                                onChanged: (v) => run(
                                  () => repo.updateRole(r, active: v),
                                  t.commonSaved,
                                ),
                              ),
                              if (!r.isBuiltIn)
                                IconButton(
                                  tooltip: t.commonDelete,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => remove(r),
                                ),
                            ],
                          ),
                          onTap: () => edit(r),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
