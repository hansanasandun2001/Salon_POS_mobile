import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';

void main() {
  test('summary parses real JSON and tolerates missing / string numbers', () {
    final s = DashboardSummary.fromJson({
      'revenue': 24800.5,
      'appointments': 3,
      'cancelled_appointments': 1,
      'appointment_rate': 67,
      'customers': '5',
      'payments': 100,
    });
    expect(s.revenue, 24800.5);
    expect(s.customers, 5);
    expect(s.soldProducts, 0);
  });

  test('ranked item reads orders (services) or quantity (products)', () {
    expect(RankedItem.fromJson({'name': 'Cut', 'orders': 4}).count, 4);
    expect(RankedItem.fromJson({'name': 'Gel', 'quantity': 7}).count, 7);
  });

  test('empty data is detected', () {
    expect(const DashboardData(summary: DashboardSummary()).isEmpty, isTrue);
    expect(
      const DashboardData(summary: DashboardSummary(revenue: 1)).isEmpty,
      isFalse,
    );
  });
}
