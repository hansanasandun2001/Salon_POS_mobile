import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session.dart';

void main() {
  const owner = Session(role: UserRole.owner);
  const staff = Session(
    role: UserRole.staff,
    permissions: {'checkout.create': true, 'ledger.view': false},
  );

  test('logged out can do nothing', () {
    expect(const Permissions(null).can('checkout.create'), isFalse);
    expect(const Permissions(null).can(null), isFalse);
  });

  test('owner can do everything', () {
    expect(const Permissions(owner).can('anything.at.all'), isTrue);
  });

  test('staff only gets keys that are true', () {
    const p = Permissions(staff);
    expect(p.can('checkout.create'), isTrue);
    expect(p.can('ledger.view'), isFalse);
    expect(p.can('missing.key'), isFalse);
    expect(p.can(null), isTrue);
  });

  test('filter and redirect', () {
    const p = Permissions(staff);
    final items = [('Home', null), ('Ledger', 'ledger.view')];
    expect(p.filter(items, (i) => i.$2).map((i) => i.$1), ['Home']);
    expect(p.redirectIfDenied('ledger.view', '/no-access'), '/no-access');
    expect(p.redirectIfDenied('checkout.create', '/no-access'), isNull);
  });

  test('full-access roles match exactly; look-alikes are staff', () {
    for (final r in [
      'admin',
      'Owner',
      ' salon_admin ',
      'Salon Manager',
      'superuser',
    ]) {
      expect(
        Session.fromLoginResponse({'role': r}).role,
        UserRole.owner,
        reason: r,
      );
    }
    for (final r in ['receptionist', 'admin_assistant', 'owner_friend', '']) {
      expect(
        Session.fromLoginResponse({'role': r}).role,
        UserRole.staff,
        reason: r,
      );
    }
  });

  test('unknown role from backend is treated as staff', () {
    final s = Session.fromLoginResponse({'role': 'cashier'});
    expect(s.role, UserRole.staff);
  });

  test('real login JSON: owner/admin = owner, permissions are read', () {
    final json = {
      'access_token': 'a',
      'user_id': 'u1',
      'salon_id': 's1',
      'salon_name': 'Test Salon',
      'role': 'Admin',
      'permissions': {'viewProducts': true, 'manageStaff': false},
    };
    final s = Session.fromLoginResponse(json);
    expect(s.role, UserRole.owner);
    expect(s.businessId, 's1');
    expect(s.permissions['viewProducts'], isTrue);
    final staff = Session.fromLoginResponse({...json, 'role': 'Cashier'});
    expect(Permissions(staff).can('viewProducts'), isTrue);
    expect(Permissions(staff).can('manageStaff'), isFalse);
  });
}
