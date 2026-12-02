import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/network/api_client.dart';

/// Answer of "send / resend the code".
class ResetCodeSent {
  const ResetCodeSent({
    required this.sessionId,
    this.maskedEmail = '',
    this.cooldownSeconds = 30,
  });

  final String sessionId;
  final String maskedEmail;

  /// Seconds before "Resend code" may be pressed again.
  final int cooldownSeconds;

  factory ResetCodeSent.fromJson(Map<String, dynamic> j) => ResetCodeSent(
    sessionId: J.str(j, ['session_id']),
    maskedEmail: J.str(j, ['masked_email']),
    cooldownSeconds: J.integer(j, ['cooldown_seconds'], 30),
  );
}

/// Forgot password (WEB_REFERENCE §0 auth): initiate → verify-otp →
/// confirm, plus resend. Live-checked 2026-12-01 (initiate answers the same
/// for unknown e-mails, so nobody can probe which accounts exist).
class PasswordResetRepository {
  const PasswordResetRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/auth/password-reset';

  Future<ResetCodeSent> initiate(String email) async => ResetCodeSent.fromJson(
    await _client.post<Map<String, dynamic>>(
      '$_base/initiate',
      receiveTimeout: ApiClient.otpTimeout,
      data: {'email': email},
    ),
  );

  Future<ResetCodeSent> resend(String sessionId, String email) async =>
      ResetCodeSent.fromJson(
        await _client.post<Map<String, dynamic>>(
          '$_base/resend-otp',
          receiveTimeout: ApiClient.otpTimeout,
          data: {'session_id': sessionId, 'email': email},
        ),
      );

  /// Returns the verification token for [confirm].
  Future<String> verify(String sessionId, String email, String otp) async {
    final j = await _client.post<Map<String, dynamic>>(
      '$_base/verify-otp',
      data: {'session_id': sessionId, 'email': email, 'otp': otp},
    );
    return J.str(j, ['verification_token']);
  }

  Future<void> confirm(String token, String email, String newPassword) =>
      _client.post<dynamic>(
        '$_base/confirm',
        data: {
          'verification_token': token,
          'email': email,
          'new_password': newPassword,
        },
      );
}

final passwordResetRepositoryProvider = Provider<PasswordResetRepository>(
  (ref) => PasswordResetRepository(ref.watch(apiClientProvider)),
);
