import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/shell/shell_nav.dart';

/// Home scaffold: the current tab page + bottom nav built from the active
/// module (tabs hidden by permission). Used as the go_router ShellRoute.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final module = ref.watch(activeModuleProvider);
    final items = visibleNavItems(module, ref.watch(permissionsProvider));
    final location = GoRouterState.of(context).uri.path;
    final index = items.indexWhere(
      (i) => location == i.path || location.startsWith('${i.path}/'),
    );

    return Scaffold(
      body: child,
      // NavigationBar needs at least 2 tabs.
      bottomNavigationBar: items.length < 2
          ? null
          : NavigationBar(
              height: AppSizes.bottomNavHeight,
              selectedIndex: index < 0 ? 0 : index,
              onDestinationSelected: (i) => context.go(items[i].path),
              destinations: [
                for (final item in items)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon ?? item.icon),
                    label: item.label(context),
                  ),
              ],
            ),
    );
  }
}
