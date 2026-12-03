import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/platform/auth/data/auth_repository.dart';
import 'package:pos/platform/auth/presentation/login_lock.dart';

/// State: idle / loading / error. On success the session changes and the
/// router redirects away from Login by itself.
class LoginController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit(String email, String password) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(authRepositoryProvider)
          .login(email: email.trim(), password: password);
      // After a successful login the router leaves this screen, which
      // disposes this controller: do not touch `state` then.
      if (ref.mounted) state = const AsyncData(null);
    } on ApiException catch (e, st) {
      // "Too many attempts": lock the form for the time the server asked.
      if (e.type == ApiErrorType.rateLimited) {
        ref.read(loginLockProvider.notifier).lockFor(e.retryAfterOrDefault);
      }
      if (ref.mounted) state = AsyncError(e, st);
    }
  }

  /// Clears a shown error (e.g. when the lock ends).
  void reset() => state = const AsyncData(null);
}

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, AsyncValue<void>>(
      LoginController.new,
    );
