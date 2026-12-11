import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/state/no_auto_retry.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/shared/offline_copy.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async =>
      const Session(role: UserRole.owner, businessId: 'b1');
}

void main() {
  late AppDatabase db;
  late ProviderContainer c;
  var online = true;

  final probe = FutureProvider.autoDispose<Map<String, dynamic>>(
    (ref) => rememberOffline<Map<String, dynamic>>(
      ref,
      key: 'k',
      load: () async {
        if (!online) {
          throw const ApiException(type: ApiErrorType.network, message: 'x');
        }
        return {'name': 'Glow Salon'};
      },
      toJson: (v) => v,
      fromJson: (j) => j! as Map<String, dynamic>,
    ),
  );

  setUp(() async {
    online = false;
    db = AppDatabase(NativeDatabase.memory());
    c = ProviderContainer(
      retry: noAutoRetry, // same as the app
      overrides: [
        sessionProvider.overrideWith(_Owner.new),
        cacheDaoProvider.overrideWithValue(CacheDao(db, MetaDao(db))),
      ],
    );
    await c.read(sessionProvider.future);
    // Like a screen watching it (an only-read autoDispose provider is
    // disposed while loading).
    c.listen(probe, (_, _) {});
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  test('offline with no copy: the network error is shown', () async {
    online = false;
    c.invalidate(probe);
    // Riverpod 3 wraps provider errors (ProviderException).
    await expectLater(
      c.read(probe.future),
      throwsA(predicate((e) => '$e'.contains('ApiException'))),
    );
  });

  test('online keeps a copy; offline returns it', () async {
    online = true;
    c.invalidate(probe);
    expect(await c.read(probe.future), {'name': 'Glow Salon'});
    c.invalidate(probe);
    online = false;
    expect(await c.read(probe.future), {'name': 'Glow Salon'});
  });

  test('appointment survives the JSON round trip', () {
    const a = Appointment(
      id: 'a1',
      number: 'APT-001',
      customerName: 'Nimali',
      customerPhone: '0771234567',
      staffName: 'Kamal',
      date: '2026-12-09',
      startTime: '10:30',
      status: 'approved',
      notes: '',
      total: 2500,
      services: [
        AppointmentService(
          serviceId: 's1',
          name: 'Cut',
          unitPrice: 2500,
          durationMinutes: 45,
          quantity: 1,
        ),
      ],
    );
    final b = Appointment.fromJson(a.toJson());
    expect(b.number, 'APT-001');
    expect(b.total, 2500);
    expect(b.services.single.name, 'Cut');
    expect(b.canCheckout, isTrue);
  });
}
