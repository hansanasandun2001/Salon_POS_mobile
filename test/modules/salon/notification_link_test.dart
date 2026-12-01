import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/notifications/notifications_feature.dart';

void main() {
  test('web links map to app routes', () {
    expect(mapNotificationLink('/appointments'), '/salon/appointments');
    expect(mapNotificationLink('/appointments/abc-123'), '/salon/appointments');
    expect(mapNotificationLink('/products?low=1'), '/salon/products');
    expect(mapNotificationLink('/ledger/expenses'), '/salon/ledger/expenses');
    expect(
      mapNotificationLink('/settings?section=notifications'),
      '/salon/settings',
    );
  });

  test('empty or unknown links open nothing', () {
    expect(mapNotificationLink(''), isNull);
    expect(mapNotificationLink('/something-else'), isNull);
    expect(mapNotificationLink('https://example.com/x'), isNull);
  });
}
