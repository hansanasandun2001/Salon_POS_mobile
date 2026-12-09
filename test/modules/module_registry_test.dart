import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/modules/salon/salon_module.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_nav.dart';

void main() {
  test('moduleFor finds salon and never crashes on unknown types', () {
    expect(moduleFor('salon'), isA<SalonModule>());
    expect(moduleFor('retail').isAvailable, isFalse);
    final unknown = moduleFor('spa-2099');
    expect(unknown.id, 'spa-2099');
    expect(unknown.isAvailable, isFalse);
  });

  test('module ids are unique', () {
    final ids = allModules.map((m) => m.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('owner sees the 4 salon tabs (no More)', () {
    const p = Permissions(Session(role: UserRole.owner));
    final items = visibleNavItems(const SalonModule(), p);
    expect(items.map((i) => i.path), [
      SalonModule.dashboardPath,
      SalonModule.appointmentsPath,
      SalonModule.checkoutPath,
      SalonModule.productsPath,
    ]);
    expect(homePath(const SalonModule(), p), SalonModule.dashboardPath);
  });

  test('staff sees only allowed tabs; home = first allowed', () {
    const p = Permissions(
      Session(
        role: UserRole.staff,
        permissions: {SalonPermissions.checkoutCreate: true},
      ),
    );
    final paths = visibleNavItems(const SalonModule(), p).map((i) => i.path);
    expect(paths, [SalonModule.dashboardPath, SalonModule.checkoutPath]);
    expect(homePath(const SalonModule(), p), SalonModule.dashboardPath);
  });

  test('permissionFor matches tab roots and sub-pages', () {
    const m = SalonModule();
    expect(
      m.permissionFor('/salon/checkout/pay'),
      SalonPermissions.checkoutCreate,
    );
    expect(m.permissionFor('/salon/dashboard'), SalonPermissions.dashboardView);
    expect(m.permissionFor('/more'), isNull);
  });
}
