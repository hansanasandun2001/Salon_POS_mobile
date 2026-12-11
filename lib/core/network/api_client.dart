import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_expired_notice.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/auth/session_scope.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/db/db_offline_get_cache.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/network/offline_get_cache.dart';
import 'package:pos/core/network/token_store.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/core/utils/logger.dart';

/// Path of the refresh endpoint (see docs/API.md).
const String _refreshPath = '/api/v1/auth/refresh';

/// Paths that must never trigger a token refresh on 401.
const List<String> _noRefreshPaths = [
  '/api/v1/auth/login',
  '/api/v1/auth/register',
  '/api/v1/auth/password-reset',
  _refreshPath,
];

/// The ONE HTTP client of the app: base URL, Bearer token, refresh on 401,
/// error mapping to [ApiException]. Screens never use Dio directly.
class ApiClient {
  ApiClient({
    required this.tokens,
    this.onSessionExpired,
    this.offlineCache,
    String? baseUrl,
    Dio? dio,
  }) : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl ?? Env.apiBaseUrl
      ..connectTimeout =
          const Duration(seconds: 30) // Azure cold start
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers['Accept'] = 'application/json';
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final Dio _dio;
  final TokenStore tokens;

  /// Called when refresh fails: the app must clear the session → Login.
  final void Function()? onSessionExpired;

  /// Last good answer of each business GET, returned when there is no
  /// internet (read-only offline lists). null = off (logged out, tests).
  final OfflineGetCache? offlineCache;

  /// Which GETs are kept for offline reading: business data only (never
  /// auth, never files).
  static bool keepsOfflineCopy(String path) =>
      path.startsWith('/api/v1/salon/') && !path.endsWith('pdf');

  static String _copyKey(String path, Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return path;
    final keys = query.keys.toList()..sort();
    return '$path?${[for (final k in keys) '$k=${query[k]}'].join('&')}';
  }

  Future<void>? _refreshing;

  /// Online: the answer (and an offline copy for business data). No
  /// internet / no answer: the last copy of the same GET, if any.
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) async {
    final cache = keepsOfflineCopy(path) ? offlineCache : null;
    try {
      final v = await _send<T>(
        () =>
            _dio.get<T>(path, queryParameters: query, cancelToken: cancelToken),
      );
      if (cache != null) unawaited(cache.save(_copyKey(path, query), v));
      return v;
    } on ApiException catch (e) {
      final offline =
          e.type == ApiErrorType.network || e.type == ApiErrorType.timeout;
      if (cache == null || !offline) rethrow;
      final copy = await cache.read(_copyKey(path, query));
      if (copy is T) return copy;
      rethrow;
    }
  }

  /// Downloads a file (PDF ...) as bytes, e.g. an invoice PDF.
  Future<List<int>> getBytes(String path, {Map<String, dynamic>? query}) =>
      _send<List<int>>(
        () => _dio.get<List<int>>(
          path,
          queryParameters: query,
          options: Options(
            responseType: ResponseType.bytes,
            headers: {'Accept': 'application/pdf'},
          ),
        ),
      );

  /// [receiveTimeout] overrides the default 30 s, e.g. for calls where the
  /// server sends an e-mail before it answers (OTP codes).
  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? headers,
    Duration? receiveTimeout,
  }) => _send<T>(
    () => _dio.post<T>(
      path,
      data: data,
      options: Options(headers: headers, receiveTimeout: receiveTimeout),
    ),
  );

  /// Wait time for calls that send an OTP e-mail / SMS (live server: 16–40 s).
  static const otpTimeout = Duration(seconds: 90);

  Future<T> put<T>(String path, {Object? data}) =>
      _send<T>(() => _dio.put<T>(path, data: data));

  Future<T> patch<T>(String path, {Object? data}) =>
      _send<T>(() => _dio.patch<T>(path, data: data));

  Future<T> delete<T>(String path, {Object? data}) =>
      _send<T>(() => _dio.delete<T>(path, data: data));

  Future<T> _send<T>(Future<Response<T>> Function() call) async {
    try {
      final res = await call();
      return res.data as T;
    } on DioException catch (e) {
      final error = e.error;
      // The refresh step may already have produced an ApiException.
      if (error is ApiException) throw error;
      throw ApiException.fromDio(e);
    }
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokens.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    AppLogger.d('${options.method} ${options.path}', tag: 'api');
    handler.next(options);
  }

  Future<void> _onError(DioException e, ErrorInterceptorHandler handler) async {
    final path = e.requestOptions.path;
    final canRefresh =
        e.response?.statusCode == 401 &&
        e.requestOptions.extra['retried'] != true &&
        !_noRefreshPaths.any(path.startsWith);
    if (!canRefresh) return handler.next(e);

    try {
      // Many requests may fail at once: refresh only one time for all.
      await (_refreshing ??= _refresh().whenComplete(() => _refreshing = null));
    } on ApiException catch (refreshError) {
      return handler.reject(
        DioException(
          requestOptions: e.requestOptions,
          response: e.response,
          type: DioExceptionType.badResponse,
          error: refreshError,
        ),
      );
    }

    // Retry the original request once with the new token.
    final opts = e.requestOptions..extra['retried'] = true;
    final token = await tokens.readAccessToken();
    opts.headers['Authorization'] = 'Bearer $token';
    try {
      handler.resolve(await _dio.fetch<dynamic>(opts));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Gets new tokens. Uses a clean Dio (no interceptors) to avoid loops.
  /// ASSUMPTION (see docs/BACKEND_QUESTIONS.md Q1): body {"refresh_token": ...}
  /// and the response has `access_token` + `refresh_token`.
  Future<void> _refresh() async {
    final refreshToken = await tokens.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expire();
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        message: 'Session expired.',
        statusCode: 401,
      );
    }
    try {
      final res =
          await Dio(
            BaseOptions(
              baseUrl: _dio.options.baseUrl,
              connectTimeout: _dio.options.connectTimeout,
              receiveTimeout: _dio.options.receiveTimeout,
            ),
          ).post<Map<String, dynamic>>(
            _refreshPath,
            data: {'refresh_token': refreshToken},
          );
      final data = res.data ?? const {};
      final access = data['access_token'] as String?;
      if (access == null) throw const FormatException('no access_token');
      await tokens.saveTokens(
        accessToken: access,
        refreshToken: (data['refresh_token'] as String?) ?? refreshToken,
      );
    } on DioException catch (e) {
      final err = ApiException.fromDio(e);
      // Only a real "refresh rejected" (or a broken refresh endpoint, 5xx: the
      // live server returns 500 on a valid token) logs the user out so they can
      // sign in again; no internet does not.
      if (err.type == ApiErrorType.unauthorized ||
          err.type == ApiErrorType.validation ||
          err.type == ApiErrorType.server ||
          err.type == ApiErrorType.forbidden) {
        await _expire();
      }
      throw err;
    } on FormatException catch (e, st) {
      // Only the message: the exception's source may hold the token body.
      AppLogger.e(
        'Bad refresh response',
        error: e.message,
        stackTrace: st,
        tag: 'api',
      );
      await _expire();
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        message: 'Session expired.',
        statusCode: 401,
      );
    }
  }

  Future<void> _expire() async {
    await tokens.clear();
    onSessionExpired?.call();
  }
}

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => ref.watch(secureStoreProvider),
);

/// Rebuilt when the user / business changes ([sessionScopeProvider]), which
/// also rebuilds every repository and drops the old salon's cached data.
final apiClientProvider = Provider<ApiClient>((ref) {
  ref.watch(sessionScopeProvider);
  final biz = ref.read(sessionProvider).value?.businessId ?? '';
  return ApiClient(
    tokens: ref.watch(tokenStoreProvider),
    // Read-only offline lists: last good answer per business.
    offlineCache: biz.isEmpty
        ? null
        : DbOfflineGetCache(ref.read(cacheDaoProvider), biz),
    // Refresh was rejected → forget the session → router sends user to Login,
    // which shows "Your session has expired" (never a broken screen).
    onSessionExpired: () {
      if (ref.read(sessionProvider).value == null) return;
      ref.read(sessionExpiredNoticeProvider.notifier).show();
      ref.read(sessionProvider.notifier).signOut();
    },
  );
});
