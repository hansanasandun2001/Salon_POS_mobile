import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/utils/validators.dart';

void main() {
  test('Env is empty when API_BASE_URL is not defined', () {
    expect(Env.apiBaseUrl, isEmpty);
    expect(Env.hasApiBaseUrl, isFalse);
  });

  test('base URL must be https (http only when allowed)', () {
    expect(
      Env.isSafeBaseUrl('https://a.example.com', allowHttp: false),
      isTrue,
    );
    expect(
      Env.isSafeBaseUrl('http://a.example.com', allowHttp: false),
      isFalse,
    );
    expect(Env.isSafeBaseUrl('http://10.0.2.2:8000', allowHttp: true), isTrue);
    expect(Env.isSafeBaseUrl('ftp://a.com', allowHttp: true), isFalse);
    expect(Env.isSafeBaseUrl('', allowHttp: true), isFalse);
  });

  test(
    'Salora web URL defaults to the live web (register / referral links)',
    () {
      expect(Env.saloraWebUrl, 'https://sribeessalora.netlify.app');
      expect(Env.registerUrl, 'https://sribeessalora.netlify.app/register');
    },
  );

  test('password minimum is 6 (same as the web)', () {
    expect(Validators.password('12345'), isFalse);
    expect(Validators.password('123456'), isTrue);
  });

  test('validators', () {
    expect(Validators.email('a@b.lk'), isTrue);
    expect(Validators.email('a@b'), isFalse);
    expect(Validators.phone('+94 77 123 4567'), isTrue);
    expect(Validators.phone('12'), isFalse);
    expect(Validators.amount('1,200.50'), isTrue);
    expect(Validators.amount('-5'), isFalse);
    expect(Validators.amount('abc'), isFalse);
  });
}
