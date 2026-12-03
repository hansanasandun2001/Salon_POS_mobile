import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/platform/auth/data/auth_api.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';

/// Login logic: call the API, build a [Session], save it with the tokens.
/// Throws [ApiException] on failure.
class AuthRepository {
  const AuthRepository(this._api, this._ref);
  final AuthApi _api;
  final Ref _ref;

  Future<void> login({required String email, required String password}) async {
    final json = await _api.login(email: email, password: password);
    await _signIn(json);
  }

  /// New account from register/complete: saved exactly like a login. When
  /// the answer has no refresh token, a normal login with the same e-mail +
  /// password gets one (otherwise the session would end after 1 hour).
  Future<void> signInWithRegistration(
    RegisterResult r, {
    required String email,
    required String password,
  }) async {
    if (r.accessToken.isEmpty) {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Unexpected registration response.',
      );
    }
    final refresh = r.refreshToken ?? '';
    if (refresh.isEmpty) {
      await login(email: email.trim(), password: password);
      return;
    }
    await _signIn(r.toLoginJson());
  }

  Future<void> _signIn(Map<String, dynamic> json) async {
    final access = json['access_token'];
    final refresh = json['refresh_token'];
    if (access is! String || refresh is! String || refresh.isEmpty) {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Unexpected login response.',
      );
    }
    final notifier = _ref.read(sessionProvider.notifier);
    var session = Session.fromLoginResponse(json);
    // A fresh password login: biometric must be turned on again afterwards.
    await _ref.read(secureStoreProvider).saveBiometricChoiceReset();
    await notifier.signIn(
      session: session,
      accessToken: access,
      refreshToken: refresh,
    );
    // Login has no name/email: fetch them. Failure here must not block login.
    try {
      session = session.withProfile(await _api.me());
      await notifier.replaceSession(session);
    } on ApiException {
      // Keep the basic session; the name stays empty until the next start.
    }
  }

  /// App start with a saved session: reads `/auth/me` once so a changed name,
  /// role or permission set (owner edited the staff role) applies without a
  /// new login. Any failure keeps the saved session (offline start works).
  Future<void> refreshProfile() async {
    final current = _ref.read(sessionProvider).value;
    if (current == null) return;
    try {
      final me = await _api.me();
      final now = _ref.read(sessionProvider).value;
      // Logged out or switched business while the call ran: do nothing.
      if (now == null || now.businessId != current.businessId) return;
      await _ref
          .read(sessionProvider.notifier)
          .replaceSession(now.withProfile(me));
    } on ApiException {
      // Keep the saved session.
    }
  }

  /// Moves the user to another business: new token + session, and the local
  /// cache of the old business is wiped first.
  Future<void> switchBusiness(String salonId) async {
    final json = await _api.switchSalon(salonId);
    final access = json['access_token'];
    final refresh = json['refresh_token'];
    if (access is! String) {
      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Unexpected response.',
      );
    }
    await _ref.read(appDatabaseProvider).wipe();
    final notifier = _ref.read(sessionProvider.notifier);
    var session = Session.fromLoginResponse(json);
    await notifier.signIn(
      session: session,
      accessToken: access,
      refreshToken: (refresh is String && refresh.isNotEmpty)
          ? refresh
          : (await _ref.read(secureStoreProvider).readRefreshToken()) ?? '',
    );
    try {
      session = session.withProfile(await _api.me());
      await notifier.replaceSession(session);
    } on ApiException {
      // Basic session is enough; the name returns on the next start.
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(authApiProvider), ref),
);
