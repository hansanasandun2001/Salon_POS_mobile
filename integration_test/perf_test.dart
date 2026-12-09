// Frame-time measurement (docs/PERFORMANCE.md). Runs only when a QA login is
// passed at run time; the login is NEVER stored in the repo:
//   flutter drive --profile --driver=test_driver/perf_driver.dart \
//     --target=integration_test/perf_test.dart \
//     --dart-define-from-file=env/prod.json \
//     --dart-define=QA_EMAIL=... --dart-define=QA_PASSWORD=...
// Writes build/perf/<screen>.json (frame build / raster times, missed frames).
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/main.dart' as app;

import 'helpers.dart';

const _email = String.fromEnvironment('QA_EMAIL');
const _password = String.fromEnvironment('QA_PASSWORD');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('scroll the main screens', skip: _email.isEmpty, (tester) async {
    await app.main();
    await reachLogin(tester);

    // On a device the test keyboard is not registered: set the text through
    // the fields' controllers (the form reads them on Sign in).
    final fields = find.byType(TextField);
    tester.widget<TextField>(fields.at(0)).controller!.text = _email;
    tester.widget<TextField>(fields.at(1)).controller!.text = _password;
    await tester.pump();
    final signIn = find.text('Sign in');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    // The live server can take a while on a cold start.
    await pumpUntil(
      tester,
      find.byType(AppNavBar),
      timeout: const Duration(seconds: 120),
    );
    final notNow = find.text('Not now');
    await pumpFor(tester, const Duration(seconds: 2));
    if (notNow.evaluate().isNotEmpty) await tester.tap(notNow);

    Future<void> scroll() async {
      final list = find.byType(Scrollable).first;
      for (var i = 0; i < 3; i++) {
        await tester.fling(list, const Offset(0, -900), 2500);
        await pumpFor(tester, const Duration(milliseconds: 900));
      }
      for (var i = 0; i < 3; i++) {
        await tester.fling(list, const Offset(0, 900), 2500);
        await pumpFor(tester, const Duration(milliseconds: 900));
      }
    }

    // Frame timings straight from the engine (watchPerformance needs a VM
    // service connection from the device, which emulators refuse).
    final report = <String, dynamic>{};
    Future<void> measure(String key, Future<void> Function() open) async {
      await open();
      // Let the screen load its data from the server first.
      await pumpFor(tester, const Duration(seconds: 12));
      final timings = <FrameTiming>[];
      void collect(List<FrameTiming> t) => timings.addAll(t);
      SchedulerBinding.instance.addTimingsCallback(collect);
      await scroll();
      await pumpFor(tester, const Duration(milliseconds: 500));
      SchedulerBinding.instance.removeTimingsCallback(collect);
      report[key] = frameSummary(timings);
    }

    Future<void> tab(String label) async {
      await tester.tap(
        find.descendant(of: find.byType(AppNavBar), matching: find.text(label)),
      );
    }

    await measure('dashboard', () async {});
    await measure('appointments', () => tab('Appt'));
    await measure('pos', () => tab('POS'));
    await measure('customers', () async {
      // 1.1.2: no More tab - Customers is in the side drawer.
      await tester.tap(find.byTooltip('Menu').first);
      await pumpFor(tester, const Duration(seconds: 1));
      await tester.tap(find.text('Customers').last);
    });
    binding.reportData = report;
  });
}

/// Build / raster times in ms (avg, p90, p99) and frames over the 16.7 ms
/// budget of a 60 Hz screen.
Map<String, num> frameSummary(List<FrameTiming> t) {
  double ms(Duration d) => d.inMicroseconds / 1000;
  List<double> sorted(Iterable<double> v) => v.toList()..sort();
  final build = sorted(t.map((f) => ms(f.buildDuration)));
  final raster = sorted(t.map((f) => ms(f.rasterDuration)));
  double pct(List<double> v, double q) =>
      v.isEmpty ? 0 : v[((v.length - 1) * q).round()];
  double avg(List<double> v) =>
      v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;
  const budget = 1000 / 60;
  return {
    'frames': t.length,
    'build_avg_ms': avg(build),
    'build_p90_ms': pct(build, .9),
    'build_p99_ms': pct(build, .99),
    'raster_avg_ms': avg(raster),
    'raster_p90_ms': pct(raster, .9),
    'raster_p99_ms': pct(raster, .99),
    'missed_build': build.where((v) => v > budget).length,
    'missed_raster': raster.where((v) => v > budget).length,
  };
}
