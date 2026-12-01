import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/modules/salon/salon_module.dart';
import 'package:pos/platform/shell/more_sheet.dart';
import 'package:pos/platform/shell/role_label.dart';

void main() {
  const salon = SalonModule();

  test('owner: More has the web pages, none of the bottom tabs', () {
    final paths = morePages(
      salon,
      const Permissions(Session(role: UserRole.owner)),
    ).map((p) => p.path).toList();
    expect(
      paths,
      containsAll([
        SalonModule.customersPath,
        SalonModule.staffPath,
        SalonModule.incomePath,
        SalonModule.expensesPath,
        SalonModule.settingsPath,
        SalonModule.packagesPath,
      ]),
    );
    for (final tab in salon.bottomNav) {
      expect(paths, isNot(contains(tab.path)));
    }
    expect(paths.toSet().length, paths.length, reason: 'no duplicates');
  });

  test('staff without keys: only Settings (Security) and Packages', () {
    final paths = morePages(
      salon,
      const Permissions(Session(role: UserRole.staff)),
    ).map((p) => p.path).toList();
    expect(paths, [SalonModule.settingsPath, SalonModule.packagesPath]);
  });

  test('display name comes from the e-mail like the web', () {
    expect(
      displayName(
        const Session(role: UserRole.owner, userEmail: 'anju.perera@x.lk'),
      ),
      'Anju Perera',
    );
    expect(
      displayName(const Session(role: UserRole.owner, userEmail: 'admin@x')),
      'Admin',
    );
  });
}
