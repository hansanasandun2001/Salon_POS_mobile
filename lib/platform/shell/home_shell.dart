import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/shell/app_drawer.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/shell/biometric_offer.dart';
import 'package:pos/platform/shell/more_sheet.dart';
import 'package:pos/platform/shell/platform_banner.dart';
import 'package:pos/platform/shell/shell_nav.dart';
import 'package:pos/platform/shell/shell_scaffold_key.dart';

/// Home scaffold: the current page + side drawer + bottom nav of the main
/// screens (from the active module, hidden by permission). Used as the
/// go_router ShellRoute. Everything else is reached from the drawer.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  void initState() {
    super.initState();
    // First login on this phone: offer fingerprint / face login (once).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) offerBiometricLogin(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) {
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

    // Module tabs + "More" (opens the web-style More sheet; it is not a
    // page). On a page reached from More (Customers, Staff ...) no tab looks
    // selected.
    final Widget bar = AppNavBar(
      selectedIndex: inactive ? null : index,
      onSelected: (i) => i < items.length
          ? context.go(items[i].path)
          : showMoreSheet(context),
      items: [
        for (final item in items)
          AppNavItem(
            icon: item.icon,
            selectedIcon: item.selectedIcon ?? item.icon,
            label: item.label(context),
          ),
        AppNavItem(
          icon: Icons.menu_rounded,
          selectedIcon: Icons.menu_rounded,
          label: AppLocalizations.of(context).navMore,
        ),
      ],
    );

    return Scaffold(
      key: shellScaffoldKey,
      drawer: const AppDrawer(),
      body: Column(
        children: [
          const PlatformBanner(),
          // The banner already sits below the status bar: remove that
          // padding from the page, or its header would be pushed down twice.
          Expanded(
            child: ref.watch(hasPlatformBannerProvider)
                ? MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: widget.child,
                  )
                : widget.child,
          ),
        ],
      ),
      bottomNavigationBar: bar,
    );
  }
}
