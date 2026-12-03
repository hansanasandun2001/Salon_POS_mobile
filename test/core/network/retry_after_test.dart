import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/network/retry_after.dart';

DioException _bad(
  int code,
  Object? body, {
  Map<String, List<String>>? headers,
}) => DioException(
  requestOptions: RequestOptions(path: '/api/v1/auth/login'),
  type: DioExceptionType.badResponse,
  response: Response(
    requestOptions: RequestOptions(path: '/api/v1/auth/login'),
    statusCode: code,
    data: body,
    headers: Headers.fromMap(headers ?? const {}),
  ),
);

void main() {
  group('parseRetryAfter', () {
    test('header in seconds', () {
      expect(parseRetryAfter(header: '300'), const Duration(minutes: 5));
      expect(parseRetryAfter(header: ' 42 '), const Duration(seconds: 42));
    });

    test('header as an HTTP date', () {
      final now = DateTime.utc(2026, 12, 3, 10);
      expect(
        parseRetryAfter(header: 'Thu, 03 Dec 2026 10:02:30 GMT', now: now),
        const Duration(minutes: 2, seconds: 30),
      );
    });

    test('minutes or seconds in the message', () {
      expect(
        parseRetryAfter(message: 'Too many attempts. Try again in 5 minutes.'),
        const Duration(minutes: 5),
      );
      expect(
        parseRetryAfter(message: 'Account locked for 1 minute'),
        const Duration(minutes: 1),
      );
      expect(
        parseRetryAfter(message: 'Retry after 45 seconds'),
        const Duration(seconds: 45),
      );
      expect(
        parseRetryAfter(message: 'wait 30 secs'),
        const Duration(seconds: 30),
      );
    });

    test('header wins over the message', () {
      expect(
        parseRetryAfter(header: '60', message: 'try again in 5 minutes'),
        const Duration(seconds: 60),
      );
    });

    test('nothing usable gives null; bad values are clamped', () {
      expect(parseRetryAfter(), isNull);
      expect(parseRetryAfter(header: 'soon', message: 'try later'), isNull);
      expect(parseRetryAfter(header: '0'), const Duration(seconds: 1));
      expect(parseRetryAfter(header: '-5'), const Duration(seconds: 1));
      expect(parseRetryAfter(header: '999999'), maxRetryAfter);
    });
  });

  test('looksRateLimited', () {
    for (final m in [
      'Too many login attempts',
      'Account locked. Try again later',
      'Rate limit exceeded',
      'Temporary lockout',
    ]) {
      expect(looksRateLimited(m), isTrue, reason: m);
    }
    for (final m in ['Invalid email or password', 'Plan limit reached', '']) {
      expect(looksRateLimited(m), isFalse, reason: m);
    }
    expect(looksRateLimited(null), isFalse);
  });

  group('ApiException.fromDio', () {
    test('429 with Retry-After', () {
      final e = ApiException.fromDio(
        _bad(
          429,
          {'detail': 'Too many requests'},
          headers: {
            'retry-after': ['90'],
          },
        ),
      );
      expect(e.type, ApiErrorType.rateLimited);
      expect(e.retryAfter, const Duration(seconds: 90));
      expect(e.retryAfterOrDefault, const Duration(seconds: 90));
    });

    test('plain 429 without a time or header: 5 minutes (backend answer)', () {
      final e = ApiException.fromDio(_bad(429, {'detail': 'Slow down'}));
      expect(e.type, ApiErrorType.rateLimited);
      expect(e.retryAfter, isNull);
      expect(e.retryAfterOrDefault, const Duration(minutes: 5));
      expect(e.retryAfterOrDefault, defaultRateLimitWait);
    });

    test('429 whose message gives a time uses that time', () {
      final e = ApiException.fromDio(
        _bad(429, {'detail': 'Too many requests. Try again in 2 minutes.'}),
      );
      expect(e.retryAfterOrDefault, const Duration(minutes: 2));
    });

    test('lock error (401 / 403 / 423 with "locked") is rate limited', () {
      for (final code in [401, 403, 423]) {
        final e = ApiException.fromDio(
          _bad(code, {'detail': 'Account locked. Try again in 4 minutes.'}),
        );
        expect(e.type, ApiErrorType.rateLimited, reason: '$code');
        expect(e.retryAfter, const Duration(minutes: 4));
      }
    });

    test('a lock error without a time waits 5 minutes', () {
      final e = ApiException.fromDio(
        _bad(401, {'detail': 'Too many failed attempts'}),
      );
      expect(e.type, ApiErrorType.rateLimited);
      expect(e.retryAfterOrDefault, const Duration(minutes: 5));
    });

    test('a normal wrong password stays "unauthorized"', () {
      final e = ApiException.fromDio(
        _bad(401, {'detail': 'Invalid email or password'}),
      );
      expect(e.type, ApiErrorType.unauthorized);
      expect(e.retryAfter, isNull);
    });

    test('other 4xx / 5xx are not rate limited', () {
      expect(
        ApiException.fromDio(_bad(403, {'detail': 'Plan limit reached'})).type,
        ApiErrorType.forbidden,
      );
      expect(ApiException.fromDio(_bad(500, 'x')).type, ApiErrorType.server);
    });
  });
}
