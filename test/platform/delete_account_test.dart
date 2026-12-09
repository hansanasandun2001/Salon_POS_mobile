import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/account/data/api_account_deletion_repository.dart';
import 'package:pos/platform/account/domain/account_deletion_repository.dart';
import 'package:pos/platform/account/presentation/delete_account_dialog.dart';

/// Fake server: records calls and answers with [result].
class _FakeRepo implements AccountDeletionRepository {
  _FakeRepo(this.result);
  final Object? result; // null = success, else thrown
  final calls = <String>[];

  @override
  Future<void> deleteMyAccount({required String password}) async {
    calls.add(password);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (result != null) throw result!;
  }
}

/// ApiClient stub that fails every DELETE with [status].
class _StatusClient implements ApiClient {
  _StatusClient(this.status);
  final int status;

  @override
  Future<T> delete<T>(String path, {Object? data}) async => throw ApiException(
    type: ApiErrorType.server,
    message: 'x',
    statusCode: status,
  );

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<(AppLocalizations, ValueNotifier<bool?>)> _open(
  WidgetTester tester,
  _FakeRepo repo,
) async {
  final result = ValueNotifier<bool?>(null);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [accountDeletionRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async =>
                result.value = await showDeleteAccountDialog(c),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (lookupAppLocalizations(const Locale('en')), result);
}

void main() {
  testWidgets('empty password: asks for it, server not called', (tester) async {
    final repo = _FakeRepo(null);
    final (t, result) = await _open(tester, repo);
    await tester.tap(find.text(t.accountDeleteConfirm));
    await tester.pumpAndSettle();
    expect(find.text(t.accountDeletePasswordRequired), findsOneWidget);
    expect(repo.calls, isEmpty);
    expect(result.value, isNull);
  });

  testWidgets('success: one call even on double tap, returns true', (
    tester,
  ) async {
    final repo = _FakeRepo(null);
    final (t, result) = await _open(tester, repo);
    await tester.enterText(find.byType(TextField), 'pw-1');
    await tester.tap(find.text(t.accountDeleteConfirm));
    await tester.pump();
    // Button is busy (spinner) -> a second tap does nothing.
    expect(find.text(t.accountDeleteConfirm), findsNothing);
    await tester.pumpAndSettle();
    expect(repo.calls, ['pw-1']);
    expect(result.value, isTrue);
  });

  testWidgets('server without endpoint: clear message, no fake success', (
    tester,
  ) async {
    final repo = _FakeRepo(const AccountDeletionUnavailable());
    final (t, result) = await _open(tester, repo);
    await tester.enterText(find.byType(TextField), 'pw');
    await tester.tap(find.text(t.accountDeleteConfirm));
    await tester.pumpAndSettle();
    expect(find.text(t.accountDeleteUnavailable), findsOneWidget);
    expect(result.value, isNull, reason: 'dialog stays open');
  });

  testWidgets('wrong password / network error: error shown, can retry', (
    tester,
  ) async {
    final repo = _FakeRepo(
      const ApiException(type: ApiErrorType.server, message: 'bad'),
    );
    final (t, result) = await _open(tester, repo);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.text(t.accountDeleteConfirm));
    await tester.pumpAndSettle();
    expect(find.text(t.accountDeleteFailed), findsOneWidget);
    expect(find.text(t.accountDeleteConfirm), findsOneWidget);
    await tester.tap(find.text(t.cancel));
    await tester.pumpAndSettle();
    expect(result.value, isFalse);
  });

  test('API repo maps 404 / 405 to "unavailable", keeps other errors', () {
    expect(
      ApiAccountDeletionRepository(_StatusClient(405))
          .deleteMyAccount(password: 'x'),
      throwsA(isA<AccountDeletionUnavailable>()),
    );
    expect(
      ApiAccountDeletionRepository(_StatusClient(404))
          .deleteMyAccount(password: 'x'),
      throwsA(isA<AccountDeletionUnavailable>()),
    );
    expect(
      ApiAccountDeletionRepository(_StatusClient(403))
          .deleteMyAccount(password: 'x'),
      throwsA(isA<ApiException>()),
    );
  });
}
