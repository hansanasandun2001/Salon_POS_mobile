import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/app.dart';
import 'package:pos/core/config/env.dart';

void main() {
  assert(
    Env.hasApiBaseUrl,
    'API_BASE_URL is missing. Run with --dart-define=API_BASE_URL=https://<backend-host>',
  );
  runApp(const ProviderScope(child: SaloraApp()));
}
