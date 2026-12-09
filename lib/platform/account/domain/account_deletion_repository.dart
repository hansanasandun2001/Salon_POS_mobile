/// Deletes the signed-in user's own account (Google Play rule: apps with
/// accounts need an in-app way to delete the account).
///
/// The backend has no endpoint yet (BACKEND_QUESTIONS Part 11). The API
/// implementation calls the proposed one; tests use a fake.
abstract interface class AccountDeletionRepository {
  /// Deletes the account after the server checks [password].
  ///
  /// Throws [AccountDeletionUnavailable] while the server has no endpoint,
  /// or the normal `ApiException` (wrong password, network ...).
  Future<void> deleteMyAccount({required String password});
}

/// The server does not offer account deletion (yet).
class AccountDeletionUnavailable implements Exception {
  const AccountDeletionUnavailable();
}
