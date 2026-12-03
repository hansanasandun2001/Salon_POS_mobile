import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/state/deferred_start.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/auth/data/auth_repository.dart';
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
  /// True for [_exitWindow] after the first back press on the home tab.
  bool _exitArmed = false;
  Timer? _exitTimer;
  static const _exitWindow = Duration(seconds: 2);

  /// Once per shell (app start / sign-in), after the first screen's own
  /// calls: newest role + permissions from `/auth/me`.
  Future<void> _refreshProfile() async {
    await ref.read(deferredStartProvider.future);
    if (!mounted) return;
    await ref.read(authRepositoryProvider).refreshProfile();
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    super.dispose();
  }

  /// Back on a main page: other tab -> home tab; home tab -> "press back
  /// again to exit". While the app handles back (canPop false) Android does
  /// not play its predictive "back to home" animation, which drew the whole
  /// app smaller with black borders (found 2026-12-02, Android 16 emulator).
  void _onBack(bool didPop, String location, String home) {
    if (didPop) return;
    if (location != home) {
      context.go(home);
      return;
    }
    _exitTimer?.cancel();
    setState(() => _exitArmed = true);
    _exitTimer = Timer(_exitWindow, () {
      if (mounted) setState(() => _exitArmed = false);
    });
    AppSnack.info(context, AppLocalizations.of(context).pressBackAgainToExit);
  }

  @override
  void initState() {
    super.initState();
    unawaited(_refreshProfile());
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
      onSelected: (i) =>
          i < items.length ? context.go(items[i].path) : showMoreSheet(context),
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
          label: AppLocalizations.of(context).navMoreShort,
        ),
      ],
    );

    final home = items.isEmpty ? '/' : items.first.path;
    return PopScope(
      canPop: _exitArmed && location == home,
      onPopInvokedWithResult: (didPop, _) => _onBack(didPop, location, home),
      child: Scaffold(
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
      ),
    );
  }
}
