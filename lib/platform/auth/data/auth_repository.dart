import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/platform/auth/data/auth_api.dart';

/// Login logic: call the API, build a [Session], save it with the tokens.
/// Throws [ApiException] on failure.
class AuthRepository {
  const AuthRepository(this._api, this._ref);
  final AuthApi _api;
  final Ref _ref;

  Future<void> login({required String email, required String password}) async {
    final json = await _api.login(email: email, password: password);
    final access = json['access_token'];
    final refresh = json['refresh_token'];
    if (access is! String || refresh is! String) {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Unexpected login response.',
      );
    }
    await _ref
        .read(sessionProvider.notifier)
        .signIn(
          session: Session.fromLoginResponse(json),
          accessToken: access,
          refreshToken: refresh,
        );
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(authApiProvider), ref),
);
