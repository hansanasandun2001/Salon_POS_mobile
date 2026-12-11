import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/core/storage/secure_store.dart';

/// The logged-in session, or `null` when logged out.
/// Starts as loading while it reads the phone storage (splash screen waits).
class SessionController extends AsyncNotifier<Session?> {
  SecureStore get _store => ref.read(secureStoreProvider);

  @override
  Future<Session?> build() async {
    final session = await _store.readSession();
    final refresh = await _store.readRefreshToken();
    if (session != null && refresh != null && refresh.isNotEmpty) {
      return session;
    }
    // No valid saved login: drop any leftover data (incl. the biometric flag)
    // so a fresh install can never start on the lock screen.
    if (session != null || refresh != null) await _store.clear();
    await _store.saveBiometricChoiceReset();
    return null;
  }

  /// Call after login / register-complete / switch business.
  Future<void> signIn({
    required Session session,
    required String accessToken,
    required String refreshToken,
  }) async {
    await _store.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    await _store.saveSession(session);
    // New login / new business: drop the local cache of the previous one.
    await _wipeLocalCache();
    state = AsyncData(session);
  }

  Future<void> _wipeLocalCache() async {
    try {
      await ref.read(appDatabaseProvider).wipe();
    } catch (e, st) {
      AppLogger.e('Could not wipe local DB', error: e, stackTrace: st);
    }
  }

  /// Update role/permissions (e.g. after `/auth/me`) without touching tokens.
  Future<void> replaceSession(Session session) async {
    await _store.saveSession(session);
    state = AsyncData(session);
  }

  /// Logout, or the refresh token was rejected.
  /// (Blocking logout while offline bills are pending comes with the sync task.)
  /// Wipes tokens, session AND the local database (cache, outbox) so the next
  /// user never sees this business's data.
  Future<void> signOut() async {
    // While the login is still valid (e.g. unregister the push token).
    for (final hook in ref.read(beforeSignOutProvider)) {
      try {
        await hook().timeout(const Duration(seconds: 3));
      } catch (e) {
        AppLogger.d('before sign-out step failed: $e', tag: 'auth');
      }
    }
    await _store.clear();
    await _wipeLocalCache();
    state = const AsyncData(null);
  }
}

/// Steps that must run just before logout, while the tokens still work.
/// Each gets 3 s at most; a failure never stops the logout.
final beforeSignOutProvider = Provider<List<Future<void> Function()>>(
  (ref) => [],
);

final sessionProvider = AsyncNotifierProvider<SessionController, Session?>(
  SessionController.new,
);
