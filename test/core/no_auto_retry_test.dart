import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/state/no_auto_retry.dart';

void main() {
  testWidgets('a failing first load shows the error, not an endless loader', (
    tester,
  ) async {
    var calls = 0;
    final failing = FutureProvider.autoDispose<int>((ref) async {
      calls++;
      throw Exception('server down');
    });
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutoRetry,
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) => ref
                .watch(failing)
                .when(
                  loading: () => const Text('LOADING'),
                  error: (e, _) => const Text('ERROR'),
                  data: (_) => const Text('DATA'),
                ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('ERROR'), findsOneWidget);
    expect(calls, 1);
  });
}
