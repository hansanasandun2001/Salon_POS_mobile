import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/platform/account/domain/account_deletion_repository.dart';

/// Calls the endpoint we asked the backend for (BACKEND_QUESTIONS Part 11):
/// `DELETE /api/v1/auth/me` body `{"password": "..."}` -> 200/204.
/// Until it exists the server answers 404/405 -> [AccountDeletionUnavailable].
class ApiAccountDeletionRepository implements AccountDeletionRepository {
  const ApiAccountDeletionRepository(this._client);
  final ApiClient _client;

  static const path = '/api/v1/auth/me';

  @override
  Future<void> deleteMyAccount({required String password}) async {
    try {
      await _client.delete<Object?>(path, data: {'password': password});
    } on ApiException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 405) {
        throw const AccountDeletionUnavailable();
      }
      rethrow;
    }
  }
}

final accountDeletionRepositoryProvider = Provider<AccountDeletionRepository>(
  (ref) => ApiAccountDeletionRepository(ref.watch(apiClientProvider)),
);
