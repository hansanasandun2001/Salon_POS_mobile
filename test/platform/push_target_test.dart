import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/firebase/firebase_setup.dart';
import 'package:pos/modules/salon/salon_module.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/push/push_target.dart';

const _module = SalonModule();
const _owner = Permissions(
  Session(role: UserRole.owner, businessId: 'b1', posType: 'salon'),
);
const _staff = Permissions(
  Session(
    role: UserRole.staff,
    businessId: 'b1',
    posType: 'salon',
    permissions: {SalonPermissions.appointmentsView: true},
  ),
);

String? _route(
  Map<String, dynamic> data,
  Permissions p, [
  String? biz = 'b1',
]) => pushRoute(data, module: _module, permissions: p, businessId: biz);

void main() {
  test('each push type opens its screen', () {
    expect(
      _route({'type': 'appointment'}, _owner),
      SalonModule.appointmentsPath,
    );
    expect(_route({'type': 'web_order'}, _owner), SalonModule.ordersPath);
    expect(_route({'type': 'low_stock'}, _owner), SalonModule.productsPath);
    expect(_route({'type': 'something_new'}, _owner), isNull);
  });

  test('staff without the permission stays where they are', () {
    expect(
      _route({'type': 'appointment'}, _staff),
      SalonModule.appointmentsPath,
    );
    expect(_route({'type': 'low_stock'}, _staff), isNull);
  });

  test('a push of another business never opens its data', () {
    expect(
      _route({'type': 'appointment', 'business_id': 'b2'}, _owner),
      isNull,
    );
    expect(
      _route({'type': 'appointment', 'business_id': 'b1'}, _owner),
      SalonModule.appointmentsPath,
    );
  });

  test('channels by type', () {
    expect(pushChannelOf({'type': 'web_order'}), PushChannel.orders);
    expect(pushChannelOf({'type': 'low_stock'}), PushChannel.stock);
    expect(pushChannelOf({}), PushChannel.appointments);
  });

  test('crash reports get a hash, never the business id itself', () {
    final h = CrashReports.hashId('2f6c1a3e-business-id');
    expect(h, hasLength(8));
    expect(h, CrashReports.hashId('2f6c1a3e-business-id'));
    expect(h, isNot(contains('2f6c')));
    expect(FirebaseSetup.ready, isFalse, reason: 'tests have no Firebase');
  });
}
