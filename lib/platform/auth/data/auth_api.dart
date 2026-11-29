import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/network/api_client.dart';

/// Raw calls to the auth endpoints (docs/API.md). Returns plain JSON.
class AuthApi {
  const AuthApi(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) => _client.post<Map<String, dynamic>>(
    '/api/v1/auth/login',
    data: {'email': email, 'password': password},
  );

  /// Current user + role + permissions (needs the Bearer token).
  Future<Map<String, dynamic>> me() =>
      _client.get<Map<String, dynamic>>('/api/v1/auth/me');
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(apiClientProvider)),
);
