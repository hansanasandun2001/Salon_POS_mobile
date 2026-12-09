import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/state/deferred_start.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/salon_module.dart';
import 'package:pos/platform/shell/home_shell.dart';
import 'package:pos/platform/shell/shell_scaffold_key.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async =>
      const Session(role: UserRole.owner, userEmail: 'owner@x.lk');
}

void main() {
  testWidgets('Android back closes the open drawer and stays on the page', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: SalonModule.dashboardPath,
      routes: [
        ShellRoute(
          builder: (_, _, child) => HomeShell(child: child),
          routes: [
            GoRoute(
              path: SalonModule.dashboardPath,
              builder: (_, _) => const Text('DASH'),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Owner.new),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
          // Never finishes: no /auth/me call in the test.
          deferredStartProvider.overrideWith((ref) => Completer<void>().future),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    shellScaffoldKey.currentState!.openDrawer();
    await tester.pump(const Duration(seconds: 1));
    expect(shellScaffoldKey.currentState!.isDrawerOpen, isTrue);

    await tester.binding.handlePopRoute(); // Android back
    await tester.pump(const Duration(seconds: 1));
    expect(shellScaffoldKey.currentState!.isDrawerOpen, isFalse);
    expect(find.text('DASH'), findsOneWidget);
  });
}
