import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/platform/auth/data/auth_repository.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';

/// Salon sign-up (web `register/index.tsx`): initiate → verify-otp (+ resend)
/// → complete. No token is needed for these calls.
class RegisterRepository {
  const RegisterRepository(this._client, this._auth);
  final ApiClient _client;
  final AuthRepository _auth;

  static const _base = '/api/v1/auth/register';

  Future<RegisterCodeSent> initiate(RegisterForm f) async =>
      RegisterCodeSent.fromJson(
        await _client.post<Map<String, dynamic>>(
          '$_base/initiate',
          receiveTimeout: ApiClient.otpTimeout,
          data: f.ownerJson(),
        ),
      );

  /// Returns the verification token for [complete].
  Future<String> verify(String sessionId, String email, String otp) async {
    final j = await _client.post<Map<String, dynamic>>(
      '$_base/verify-otp',
      data: {'session_id': sessionId, 'email': email.trim(), 'otp': otp},
    );
    final token = (j['verification_token'] ?? '').toString();
    if (token.isEmpty) {
      throw ApiException(
        type: ApiErrorType.validation,
        message: (j['message'] ?? 'Verification failed.').toString(),
        hasDetail: j['message'] != null,
      );
    }
    return token;
  }

  /// The answer has a NEW session id: use it from now on.
  Future<RegisterCodeSent> resend(String sessionId, String email) async =>
      RegisterCodeSent.fromJson(
        await _client.post<Map<String, dynamic>>(
          '$_base/resend-otp',
          receiveTimeout: ApiClient.otpTimeout,
          data: {'session_id': sessionId, 'email': email.trim()},
        ),
      );

  Future<SlugCheck> checkSlug(String slug) async => SlugCheck.fromJson(
    await _client.get<Map<String, dynamic>>(
      '$_base/check-slug',
      query: {'slug': slug},
    ),
    slug,
  );

  /// Code is trimmed and upper-cased like the web.
  Future<ReferralCheck> validateReferral(String code) async {
    final c = code.trim().toUpperCase();
    return ReferralCheck.fromJson(
      await _client.get<Map<String, dynamic>>(
        '/api/v1/auth/referral/validate',
        query: {'code': c},
      ),
      c,
    );
  }

  Future<RegisterResult> complete(RegisterForm f, String token) async =>
      RegisterResult.fromJson(
        await _client.post<Map<String, dynamic>>(
          '$_base/complete',
          receiveTimeout: ApiClient.otpTimeout,
          data: f.completeJson(token),
        ),
      );

  /// Saves the new account's session exactly like a password login.
  Future<void> signIn(RegisterResult r, RegisterForm f) =>
      _auth.signInWithRegistration(r, email: f.email, password: f.password);
}

final registerRepositoryProvider = Provider<RegisterRepository>(
  (ref) => RegisterRepository(
    ref.watch(apiClientProvider),
    ref.watch(authRepositoryProvider),
  ),
);
