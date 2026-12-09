import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/salon_module.dart';
import 'package:pos/platform/shell/app_drawer.dart';
import 'package:pos/platform/shell/role_label.dart';

class _Session extends SessionController {
  _Session(this._s);
  final Session _s;

  @override
  Future<Session?> build() async => _s;
}

const _owner = Session(
  role: UserRole.owner,
  roleName: 'admin',
  userEmail: 'anju.perera@x.lk',
);

/// Low-permission staff: only customers.
const _staff = Session(
  role: UserRole.staff,
  roleName: 'receptionist',
  userEmail: 'kamal@x.lk',
  permissions: {'viewCustomers': true},
);

Future<AppLocalizations> _pumpDrawer(
  WidgetTester tester,
  Session session, {
  String code = 'en',
  double scale = 1,
  Size size = const Size(360, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey<ScaffoldState>();
  final router = GoRouter(
    initialLocation: SalonModule.dashboardPath,
    routes: [
      GoRoute(
        path: SalonModule.dashboardPath,
        builder: (_, _) => Scaffold(
          key: key,
          drawer: const AppDrawer(),
          body: const SizedBox.expand(),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sessionProvider.overrideWith(() => _Session(session))],
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  key.currentState!.openDrawer();
  await tester.pumpAndSettle();
  return lookupAppLocalizations(Locale(code));
}

void main() {
  testWidgets('owner: every More item is in the drawer, once', (tester) async {
    final t = await _pumpDrawer(tester, _owner);
    // Profile header (was the More sheet header).
    expect(find.text(displayName(_owner)), findsOneWidget);
    expect(find.text(roleLabel(_owner)), findsOneWidget);
    // Expand Ledger to see Income / Expenses.
    await tester.tap(find.text(t.navLedger));
    await tester.pumpAndSettle();
    for (final label in [
      t.navServices,
      t.navCustomers,
      t.navStaff,
      t.navWebOrders,
      t.navIncome,
      t.navExpenses,
      t.navSettings,
      t.navPackages,
      t.logout,
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('low-permission staff: only allowed pages', (tester) async {
    final t = await _pumpDrawer(tester, _staff);
    expect(find.text(displayName(_staff)), findsOneWidget);
    expect(find.text(t.navCustomers), findsOneWidget);
    expect(find.text(t.navSettings), findsOneWidget);
    expect(find.text(t.navPackages), findsOneWidget);
    expect(find.text(t.logout), findsOneWidget);
    for (final hidden in [
      t.navServices,
      t.navStaff,
      t.navWebOrders,
      t.navLedger,
      t.navAppointments,
      t.navProducts,
    ]) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
  });

  for (final code in ['en', 'si', 'ta']) {
    testWidgets('$code @ 360 dp, font 1.3: drawer has no overflow', (
      tester,
    ) async {
      await _pumpDrawer(
        tester,
        _owner,
        code: code,
        scale: 1.3,
        size: const Size(360, 760),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
