import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/app.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/config/missing_config_app.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/core/widgets/friendly_error_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installFriendlyErrorWidget();
  // No API_BASE_URL (e.g. plain `flutter run`): show a clear message on the
  // screen instead of a blank page.
  if (!Env.hasApiBaseUrl) {
    runApp(const MissingConfigApp());
    return;
  }
  // Read the saved language first, so the very first frame is already right.
  String? localeCode;
  try {
    localeCode = await SecureStore().readLocaleCode();
  } catch (e, st) {
    AppLogger.e('Could not load language', error: e, stackTrace: st);
  }
  runApp(
    ProviderScope(
      overrides: [initialLocaleCodeProvider.overrideWithValue(localeCode)],
      child: const SaloraApp(),
    ),
  );
}
