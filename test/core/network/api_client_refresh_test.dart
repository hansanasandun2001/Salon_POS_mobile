import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/network/token_store.dart';

/// A tiny local server: every API call answers 401 (expired access token),
/// the refresh endpoint answers [refreshStatus] (the live server gives 500).
Future<HttpServer> _server(int refreshStatus) async {
  final s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  s.listen((req) async {
    final isRefresh = req.uri.path == '/api/v1/auth/refresh';
    req.response
      ..statusCode = isRefresh ? refreshStatus : 401
      ..headers.contentType = ContentType.json
      ..write(jsonEncode({'detail': isRefresh ? 'boom' : 'expired'}));
    await req.response.close();
  });
  return s;
}

void main() {
  for (final status in [500, 401]) {
    test(
      'expired token + refresh $status -> session expired, no hang',
      () async {
        final server = await _server(status);
        addTearDown(() => server.close(force: true));
        final tokens = MemoryTokenStore();
        await tokens.saveTokens(accessToken: 'old', refreshToken: 'r1');
        var expiredCalls = 0;
        final client = ApiClient(
          tokens: tokens,
          baseUrl: 'http://127.0.0.1:${server.port}',
          onSessionExpired: () => expiredCalls++,
        );

        await expectLater(
          client.get<dynamic>('/api/v1/salon/dashboard/summary'),
          throwsA(isA<ApiException>()),
        );
        // The app is told to sign out (login screen shows "session expired").
        expect(expiredCalls, 1);
        expect(await tokens.readRefreshToken(), isNull);
      },
    );
  }
}
