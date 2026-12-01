import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/packages/packages_feature.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';

PricingPlan plan(String id, List<String> f, {String code = ''}) =>
    PricingPlan(id: id, name: id, code: code, features: f);

void main() {
  test('keyword rules are case-insensitive and substring based', () {
    final p = plan('a', ['Online Appointment Booking', 'POS Terminal']);
    expect(planAllows(p, PlanFeature.appointments), isTrue);
    expect(planAllows(p, PlanFeature.pos), isTrue);
    expect(planAllows(p, PlanFeature.products), isFalse);
    expect(planAllows(p, PlanFeature.sharedWeb), isFalse);
  });

  test('no active plan allows nothing', () {
    expect(planAllows(null, PlanFeature.appointments), isFalse);
  });

  test('staff vs staff-settings keywords', () {
    final p = plan('a', ['Staff & Stylist management', 'Role-Based Security']);
    expect(planAllows(p, PlanFeature.staff), isTrue);
    expect(planAllows(p, PlanFeature.staffSettings), isTrue);
    expect(planAllows(plan('b', ['Staff']), PlanFeature.staff), isFalse);
  });

  test('active plan: by id, by code, else the first plan', () {
    final a = plan('1', ['x'], code: 'basic');
    final b = plan('2', ['y'], code: 'pro');
    expect(activePlanOf(PackagesData([a, b], '2', 'Pro', 'monthly')), b);
    expect(
      activePlanOf(
        PackagesData([a, b], 'zzz', 'Pro', 'monthly', currentPlanCode: 'PRO'),
      ),
      b,
    );
    expect(activePlanOf(PackagesData([a, b], null, null, '')), a);
    expect(activePlanOf(const PackagesData([], null, null, '')), isNull);
  });
}
