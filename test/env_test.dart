import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/config/env.dart';

void main() {
  test('Env is empty when API_BASE_URL is not defined', () {
    expect(Env.apiBaseUrl, isEmpty);
    expect(Env.hasApiBaseUrl, isFalse);
  });
}
