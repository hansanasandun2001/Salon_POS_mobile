import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/widgets/brand_logo.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/platform/shell/drawer_clock.dart';
import 'package:pos/platform/shell/drawer_profile_header.dart';
import 'package:pos/platform/shell/shell_nav.dart';
import 'package:pos/platform/sync/logout_guard.dart';

/// Side menu like the web sidebar: logo, pages (by permission), ledger
/// sub-menu, date/time, then Settings / Packages / Logout at the bottom.
/// Profile (name + role) sits under the logo. Since 1.1.2 this is the only
/// way to the pages that are not bottom tabs (no "More" tab).
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final module = ref.watch(activeModuleProvider);
    final perms = ref.watch(permissionsProvider);
    final location = GoRouterState.of(context).uri.path;

    List<DrawerItem> allowed(List<DrawerItem> items) =>
        perms.filter(items, (i) => i.permission);

    void open(String path) {
      Navigator.of(context).pop();
      context.go(path);
    }

    final footer = allowed(module.drawerFooterItems);

    return Drawer(
      backgroundColor: AppColors.plum,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: const BrandLogo(height: 44),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: DrawerProfileHeader(
                selected: _matches(location, profilePath),
                onTap: () => open(profilePath),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  for (final item in allowed(module.drawerItems))
                    item.children.isEmpty
                        ? _DrawerRow(
                            item: item,
                            selected: _matches(location, item.path),
                            onTap: () => open(item.path),
                          )
                        : _DrawerGroup(
                            item: item,
                            children: allowed(item.children),
                            location: location,
                            onOpen: open,
                          ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: const DrawerClock(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final item in footer)
                    _FooterButton(
                      icon: item.icon,
                      label: item.label(context),
                      onTap: () => open(item.path),
                    ),
                  _FooterButton(
                    icon: Icons.logout_rounded,
                    label: t.logout,
                    onTap: () async {
                      if (!await allowLogoutWithUnsent(context, ref)) return;
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                      await ref.read(sessionProvider.notifier).signOut();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _matches(String location, String path) =>
      location == path || location.startsWith('$path/');
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({
    required this.item,
    required this.selected,
    required this.onTap,
    this.indent = false,
  });

  final DrawerItem item;
  final bool selected;
  final VoidCallback onTap;
  final bool indent;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.rose : Colors.white;
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppSpacing.xs,
        left: indent ? AppSpacing.lg : 0,
      ),
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.field),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Icon(item.icon, size: AppSizes.iconInRow, color: color),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      item.label(context),
                      style: AppTextStyles.body.copyWith(
                        color: color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Parent row (Ledger) that expands to show its children (Income, Expenses).
class _DrawerGroup extends StatelessWidget {
  const _DrawerGroup({
    required this.item,
    required this.children,
    required this.location,
    required this.onOpen,
  });

  final DrawerItem item;
  final List<DrawerItem> children;
  final String location;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final open = children.any((c) => AppDrawer._matches(location, c.path));
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: open,
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        childrenPadding: EdgeInsets.zero,
        iconColor: Colors.white,
        collapsedIconColor: Colors.white,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(item.icon, size: AppSizes.iconInRow, color: Colors.white),
        title: Text(
          item.label(context),
          style: AppTextStyles.body.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        children: [
          for (final c in children)
            _DrawerRow(
              item: c,
              indent: true,
              selected: AppDrawer._matches(location, c.path),
              onTap: () => onOpen(c.path),
            ),
        ],
      ),
    );
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.field),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSizes.icon, color: Colors.white),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
