import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/shell/app_drawer.dart';
import 'package:pos/platform/shell/shell_nav.dart';
import 'package:pos/platform/shell/shell_scaffold_key.dart';

/// Home scaffold: the current page + side drawer + bottom nav of the main
/// screens (from the active module, hidden by permission). Used as the
/// go_router ShellRoute. Everything else is reached from the drawer.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final module = ref.watch(activeModuleProvider);
    // "More" is not a tab any more: profile = avatar, the rest = drawer.
    final items = visibleNavItems(
      module,
      ref.watch(permissionsProvider),
    ).where((i) => i.path != morePath).toList();
    final location = GoRouterState.of(context).uri.path;
    final index = items.indexWhere(
      (i) => location == i.path || location.startsWith('${i.path}/'),
    );
    final inactive = index < 0;

    Widget? bar;
    // NavigationBar needs at least 2 tabs.
    if (items.length >= 2) {
      bar = NavigationBar(
        height: AppSizes.bottomNavHeight,
        selectedIndex: inactive ? 0 : index,
        onDestinationSelected: (i) => context.go(items[i].path),
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(
                inactive ? item.icon : (item.selectedIcon ?? item.icon),
              ),
              label: item.label(context),
            ),
        ],
      );
      // On a drawer-only page (Services, Staff ...) no tab looks selected.
      if (inactive) {
        final theme = Theme.of(context);
        bar = Theme(
          data: theme.copyWith(
            navigationBarTheme: theme.navigationBarTheme.copyWith(
              indicatorColor: Colors.transparent,
              iconTheme: const WidgetStatePropertyAll(
                IconThemeData(color: AppColors.inkMuted),
              ),
              labelTextStyle: WidgetStatePropertyAll(
                (theme.navigationBarTheme.labelTextStyle?.resolve({}) ??
                        const TextStyle())
                    .copyWith(color: AppColors.inkMuted),
              ),
            ),
          ),
          child: bar,
        );
      }
    }

    return Scaffold(
      key: shellScaffoldKey,
      drawer: const AppDrawer(),
      body: child,
      bottomNavigationBar: bar,
    );
  }
}
