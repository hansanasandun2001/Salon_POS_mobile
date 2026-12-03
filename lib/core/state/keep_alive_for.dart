import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How long short catalog lists (services, staff, products, categories) are
/// reused after they were loaded, even when no screen shows them. Every
/// create / update / delete of that list refreshes it at once.
const catalogCacheFor = Duration(minutes: 2);

extension KeepAliveFor on Ref {
  /// Keeps an autoDispose provider's value for [d] after it was built, then
  /// lets it dispose normally (when nothing listens). Call only after a
  /// successful load, so failures are never cached.
  void keepAliveFor(Duration d) {
    final link = keepAlive();
    final timer = Timer(d, link.close);
    onDispose(timer.cancel);
  }
}
