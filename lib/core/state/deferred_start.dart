import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Non-critical start-up work (notification bell, platform announcements)
/// waits this long, so the first screen's own calls go first on a slow
/// server. Only the first load of an app run waits.
const deferredStartDelay = Duration(seconds: 3);

/// Completes once, [deferredStartDelay] after it is first read; later reads
/// return at once. Override with `Future.value()` in widget tests.
final deferredStartProvider = FutureProvider<void>(
  (ref) => Future<void>.delayed(deferredStartDelay),
);
