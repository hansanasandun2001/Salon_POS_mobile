import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/app.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/config/missing_config_app.dart';

void main() {
  // No API_BASE_URL (e.g. plain `flutter run`): show a clear message on the
  // screen instead of a blank page.
  if (!Env.hasApiBaseUrl) {
    runApp(const MissingConfigApp());
    return;
  }
  runApp(const ProviderScope(child: SaloraApp()));
}
