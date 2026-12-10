import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/state/blocking_task.dart';
import 'package:pos/core/state/deferred_start.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/auth/data/auth_repository.dart';
import 'package:pos/platform/push/push_controller.dart';
import 'package:pos/platform/push/push_prompt.dart';
import 'package:pos/platform/shell/app_drawer.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/shell/biometric_offer.dart';
import 'package:pos/platform/shell/platform_banner.dart';
import 'package:pos/platform/shell/root_warning.dart';
import 'package:pos/platform/shell/shell_nav.dart';
import 'package:pos/platform/shell/shell_scaffold_key.dart';
import 'package:pos/platform/sync/sync_providers.dart';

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
    // Offline sales: start the sync runner (first run + its triggers).
    // A listener (not just read) keeps it active: Riverpod pauses providers
    // nobody listens to, and then "back online" would never fire.
    ref.listenManual(syncRunnerProvider, (_, _) {});
    // Push notifications (no-op when Firebase is off).
    ref.listenManual(pushControllerProvider, (_, _) {});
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
    // Back with the drawer open closes the drawer (this PopScope would
    // otherwise swallow it: found in the 1.1.2 QA on API 34).
    final scaffold = shellScaffoldKey.currentState;
    if (scaffold != null && scaffold.isDrawerOpen) {
      scaffold.closeDrawer();
      return;
    }
    // A payment is running: stay, so the cashier sees the receipt.
    if (ref.read(blockingTaskProvider)) {
      AppSnack.info(context, AppLocalizations.of(context).busyPleaseWait);
      return;
    }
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
      if (!mounted) return;
      // Root warning first (once per phone), then the biometric offer.
      warnIfRooted(context, ref).whenComplete(() {
        if (!mounted) return;
        offerBiometricLogin(context, ref).whenComplete(() {
          if (mounted) askForPushOnce(context, ref);
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final module = ref.watch(activeModuleProvider);
    // Bottom tabs only; every other page is in the drawer (☰).
    final items = visibleNavItems(module, ref.watch(permissionsProvider));
    final location = GoRouterState.of(context).uri.path;
    final index = items.indexWhere(
      (i) => location == i.path || location.startsWith('${i.path}/'),
    );
    final inactive = index < 0;

    // On a page opened from the drawer (Customers, Staff ...) no tab looks
    // selected. A user with no tab at all gets no bar.
    final Widget? bar = items.isEmpty
        ? null
        : AppNavBar(
            selectedIndex: inactive ? null : index,
            onSelected: (i) => context.go(items[i].path),
            items: [
              for (final item in items)
                AppNavItem(
                  icon: item.icon,
                  selectedIcon: item.selectedIcon ?? item.icon,
                  label: item.label(context),
                ),
            ],
          );

    final home = items.isEmpty ? profilePath : items.first.path;
    return PopScope(
      canPop:
          _exitArmed && location == home && !ref.watch(blockingTaskProvider),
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
