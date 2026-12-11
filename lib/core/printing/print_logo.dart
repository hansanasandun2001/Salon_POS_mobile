import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Loads the shop logo for image-mode printing. Slow / no internet / bad
/// image = no logo (never blocks the print).
Future<ui.Image?> loadPrintLogo(
  String url, {
  Duration timeout = const Duration(seconds: 4),
}) async {
  if (url.isEmpty) return null;
  final done = Completer<ui.Image?>();
  final stream = NetworkImage(url).resolve(ImageConfiguration.empty);
  late final ImageStreamListener l;
  l = ImageStreamListener(
    (info, _) {
      if (!done.isCompleted) done.complete(info.image.clone());
    },
    onError: (_, _) {
      if (!done.isCompleted) done.complete(null);
    },
  );
  stream.addListener(l);
  try {
    return await done.future.timeout(timeout, onTimeout: () => null);
  } finally {
    stream.removeListener(l);
  }
}
