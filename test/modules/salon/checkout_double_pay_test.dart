import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/state/blocking_task.dart';
import 'package:pos/core/state/deferred_start.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/core/theme/palette_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_bottom_bar.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async => const Session(role: UserRole.owner);
}

class _NoClient implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Server that answers only when the test says so.
class _SlowRepo extends CheckoutRepository {
  _SlowRepo() : super(_NoClient());
  int calls = 0;
  final answer = Completer<Invoice>();

  @override
  Future<Invoice> submit({
    String? appointmentId,
    String customerName = '',
    String customerPhone = '',
    bool includeAppointmentServices = false,
    required List<CartLine> services,
    required List<CartLine> products,
    num discount = 0,
    required String method,
    required num paid,
    String? notes,
    String? orderId,
    String? customerId,
  }) {
    calls++;
    return answer.future;
  }
}

void main() {
  testWidgets('double tap on Pay = one bill; back is blocked while paying', (
    tester,
  ) async {
    final repo = _SlowRepo();
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Owner.new),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
          deferredStartProvider.overrideWith((ref) => Future.value()),
          serviceLinesProvider.overrideWith(
            (ref) async => const [
              CartLine(
                id: 's1',
                name: 'Haircut',
                unitPrice: 1500,
                isProduct: false,
              ),
            ],
          ),
          productLinesProvider.overrideWith(
            (ref) async => const [
              CartLine(
                id: 'p1',
                name: 'Gel',
                unitPrice: 900,
                isProduct: true,
                maxQuantity: 5,
              ),
            ],
          ),
          checkoutRepositoryProvider.overrideWithValue(repo),
        ],
        child: Consumer(
          builder: (c, ref, _) {
            container = ProviderScope.containerOf(c);
            return MaterialApp(
              theme: AppTheme.light(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (c, child) => PaletteScope(child: child!),
              home: const CheckoutPage(embedded: true),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final page = find.byType(Scrollable).first;
    await tester.tap(find.text('+ Add').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Cash Full'),
      200,
      scrollable: page,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash Full'));
    await tester.pumpAndSettle();

    final pay = tester
        .widget<PosBottomBar>(find.byType(PosBottomBar))
        .onComplete!;
    pay();
    pay(); // second tap of a double tap
    await tester.pump();
    expect(repo.calls, 1, reason: 'only one bill');
    expect(container.read(blockingTaskProvider), isTrue);

    // Android back while paying: page stays, "please wait" shown.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(CheckoutPage), findsOneWidget);
    expect(find.text('Payment in progress. Please wait.'), findsOneWidget);

    // Server error -> back to normal, the cashier can try again.
    repo.answer.completeError(Exception('timeout'));
    await tester.pumpAndSettle();
    expect(container.read(blockingTaskProvider), isFalse);
    expect(
      tester.widget<PosBottomBar>(find.byType(PosBottomBar)).submitting,
      isFalse,
    );
  });
}
