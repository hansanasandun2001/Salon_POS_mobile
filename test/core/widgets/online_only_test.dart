import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/l10n/app_localizations.dart';

Widget _app(Widget home, {required bool online}) => ProviderScope(
  overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(online))],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  final t = lookupAppLocalizations(const Locale('en'));

  for (final online in [true, false]) {
    testWidgets('Add button ${online ? 'online: runs' : 'offline: explains'}', (
      tester,
    ) async {
      var ran = 0;
      await tester.pumpWidget(
        _app(
          Scaffold(
            floatingActionButton: OnlineOnlyFab(
              label: const Text('Add'),
              icon: const Icon(Icons.add),
              onPressed: () => ran++,
            ),
          ),
          online: online,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pump();
      expect(ran, online ? 1 : 0);
      expect(
        find.text(t.offlineCannotDo),
        online ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('form offline: note + Save explains; worksOffline form saves', (
    tester,
  ) async {
    var saved = 0;
    Widget form({bool worksOffline = false}) => AppFormPage(
      title: 'New',
      worksOffline: worksOffline,
      onSave: () => saved++,
      children: const [Text('field')],
    );
    await tester.pumpWidget(_app(form(), online: false));
    await tester.pumpAndSettle();
    expect(find.text(t.offlineCannotDo), findsOneWidget, reason: 'note');
    await tester.tap(find.text(t.save));
    await tester.pump();
    expect(saved, 0);
  });

  testWidgets('a form that works offline (new customer) saves offline', (
    tester,
  ) async {
    var saved = 0;
    await tester.pumpWidget(
      _app(
        AppFormPage(
          title: 'New',
          worksOffline: true,
          onSave: () => saved++,
          children: const [Text('field')],
        ),
        online: false,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.save));
    expect(saved, 1);
  });
}
