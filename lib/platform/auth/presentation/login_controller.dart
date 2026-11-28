import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/platform/auth/data/auth_repository.dart';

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
      state = const AsyncData(null);
    } on ApiException catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, AsyncValue<void>>(
      LoginController.new,
    );
