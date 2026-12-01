import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/platform/shell/profile_avatar.dart';
import 'package:pos/platform/shell/role_label.dart';

/// Pages for the "More" tab: every drawer page (sub-pages flattened) that
/// is not already a bottom tab, then the footer pages. Filtered by
/// permission. Pure, so it is unit tested.
List<DrawerItem> morePages(PosModule module, Permissions perms) {
  final tabs = {for (final n in module.bottomNav) n.path};
  final out = <DrawerItem>[];
  void add(Iterable<DrawerItem> items) {
    for (final i in perms.filter(items, (x) => x.permission)) {
      if (i.children.isNotEmpty) {
        add(i.children);
      } else if (!tabs.contains(i.path)) {
        out.add(i);
      }
    }
  }

  add(module.drawerItems);
  add(module.drawerFooterItems);
  return out;
}

/// The web mobile "More" drawer (WEB_REFERENCE §6): user card, the other
/// pages, Logout.
Future<void> showMoreSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => const _MoreSheet(),
);

class _MoreSheet extends ConsumerWidget {
  const _MoreSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final pages = morePages(
      ref.watch(activeModuleProvider),
      ref.watch(permissionsProvider),
    );
    void go(String path) {
      Navigator.of(context).pop();
      context.go(path);
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          children: [
            if (session != null)
              ListTile(
                leading: ProfileAvatar(name: displayName(session)),
                title: Text(displayName(session), style: AppTextStyles.body),
                subtitle: Text(roleLabel(session)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => go(AppPaths.more),
              ),
            const Divider(),
            for (final p in pages)
              ListTile(
                leading: Icon(p.icon),
                title: Text(p.label(context)),
                onTap: () => go(p.path),
              ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.logout_rounded, color: AppColors.error),
              title: Text(
                t.logout,
                style: AppTextStyles.body.copyWith(color: AppColors.error),
              ),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(sessionProvider.notifier).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
