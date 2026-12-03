import 'package:dio/dio.dart';
import 'package:pos/core/network/retry_after.dart';

/// Wait shown for a 429 / lock when the server gives no time.
const defaultRateLimitWait = Duration(minutes: 5);

enum ApiErrorType {
  /// No internet / DNS / connection refused.
  network,
  timeout,

  /// 401 (after a refresh attempt failed, if any).
  unauthorized,

  /// 403.
  forbidden,

  /// 404.
  notFound,

  /// 400 / 409 / 422: the request was wrong; [ApiException.message] says why.
  validation,

  /// 429, or a 4xx whose text says "too many attempts" / "locked" (login
  /// lock). [ApiException.retryAfter] tells how long to wait.
  rateLimited,

  /// 5xx.
  server,
  cancelled,
  unknown,
}

/// The only error type screens/providers need to handle.
/// Repositories throw it; the UI shows [message] (or a localized text by [type]).
class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.hasDetail = false,
    this.retryAfter,
  });

  final ApiErrorType type;

  /// Backend message when there is one, else a short English fallback.
  final String message;
  final int? statusCode;

  /// field name → message, when the backend reports per-field errors.
  final Map<String, String> fieldErrors;

  /// True when [message] came from the backend (not our fallback text).
  final bool hasDetail;

  /// Wait time from the server (`Retry-After` header or the message), only
  /// for [ApiErrorType.rateLimited]. `null` = the server gave none.
  final Duration? retryAfter;

  /// [retryAfter], else 5 minutes. The backend confirmed (2026-12-03) that
  /// the wrong-password lock and the login rate limit both answer 429 with no
  /// `Retry-After` header, so 5 minutes is the agreed default.
  Duration get retryAfterOrDefault => retryAfter ?? defaultRateLimitWait;

  bool get isOffline =>
      type == ApiErrorType.network || type == ApiErrorType.timeout;

  /// Maps any Dio error to an [ApiException].
  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          type: ApiErrorType.timeout,
          message: 'The request timed out.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          type: ApiErrorType.network,
          message: 'No internet connection.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          type: ApiErrorType.cancelled,
          message: 'Request cancelled.',
        );
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException(
          type: ApiErrorType.unknown,
          message: e.message ?? 'Unknown error.',
        );
    }
  }

  static ApiException _fromResponse(Response<dynamic>? res) {
    final code = res?.statusCode;
    final parsed = _parseBody(res?.data);
    final ApiErrorType type;
    final lockedByText =
        (code == 401 || code == 403 || code == 423) &&
        looksRateLimited(parsed.message);
    if (code == 429 || lockedByText) {
      type = ApiErrorType.rateLimited;
    } else if (code == 401) {
      type = ApiErrorType.unauthorized;
    } else if (code == 403) {
      type = ApiErrorType.forbidden;
    } else if (code == 404) {
      type = ApiErrorType.notFound;
    } else if (code != null && code >= 500) {
      type = ApiErrorType.server;
    } else if (code != null && code >= 400) {
      type = ApiErrorType.validation;
    } else {
      type = ApiErrorType.unknown;
    }
    return ApiException(
      type: type,
      statusCode: code,
      message:
          parsed.message ?? 'Request failed${code == null ? '' : ' ($code)'}.',
      fieldErrors: parsed.fields,
      hasDetail: parsed.message != null,
      retryAfter: type == ApiErrorType.rateLimited
          ? parseRetryAfter(
              header: res?.headers.value('retry-after'),
              message: parsed.message,
            )
          : null,
    );
  }

  /// Backend error shape is not confirmed yet (see docs/BACKEND_QUESTIONS.md).
  /// We accept the common ones: {detail: "..."}, {message: "..."},
  /// {detail: [{loc: [...], msg: "..."}]}.
  static ({String? message, Map<String, String> fields}) _parseBody(
    dynamic data,
  ) {
    if (data is Map) {
      final detail = data['detail'] ?? data['message'] ?? data['error'];
      if (detail is String) return (message: detail, fields: const {});
      if (detail is List) {
        final fields = <String, String>{};
        String? first;
        for (final item in detail) {
          if (item is Map && item['msg'] is String) {
            final msg = item['msg'] as String;
            first ??= msg;
            final loc = item['loc'];
            if (loc is List && loc.isNotEmpty) {
              fields[loc.last.toString()] = msg;
            }
          }
        }
        return (message: first, fields: fields);
      }
    }
    if (data is String && data.isNotEmpty && data.length < 200) {
      return (message: data, fields: const {});
    }
    return (message: null, fields: const {});
  }

  @override
  String toString() => 'ApiException($type, $statusCode, $message)';
}
