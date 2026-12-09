import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/platform/device_integrity.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/shell/root_warning.dart';

/// In-memory device settings.
class _MemStore extends SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> readValue(String key) async => values[key];

  @override
  Future<void> writeValue(String key, String value) async =>
      values[key] = value;
}

Future<void> _run(WidgetTester tester, _MemStore store, DeviceRisk risk) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [secureStoreProvider.overrideWithValue(store)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () =>
                warnIfRooted(context, ref, check: () async => risk),
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

void main() {
  final t = lookupAppLocalizations(const Locale('en'));

  testWidgets('rooted phone: warning once, app keeps working', (tester) async {
    final store = _MemStore();
    await _run(tester, store, const DeviceRisk(rooted: true));
    expect(find.text(t.rootWarningMessage), findsOneWidget);
    await tester.tap(find.text(t.rootWarningOk));
    await tester.pumpAndSettle();
    expect(find.text('go'), findsOneWidget, reason: 'not blocked');
    // Second start: no dialog.
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text(t.rootWarningMessage), findsNothing);
    expect(store.values[rootWarningShownKey], '1');
  });

  testWidgets('normal phone and rooted emulator: no warning', (tester) async {
    final store = _MemStore();
    await _run(tester, store, const DeviceRisk());
    expect(find.text(t.rootWarningMessage), findsNothing);
    await _run(tester, store, const DeviceRisk(rooted: true, emulator: true));
    expect(find.text(t.rootWarningMessage), findsNothing);
    expect(store.values, isEmpty);
  });
}
