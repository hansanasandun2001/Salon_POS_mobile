import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/app.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/config/missing_config_app.dart';
import 'package:pos/core/firebase/firebase_setup.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/state/no_auto_retry.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/core/theme/theme_mode_provider.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/core/widgets/friendly_error_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind the status + navigation bars on every Android version (15+
  // forces this anyway), so older phones look the same.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  installFriendlyErrorWidget();
  // Push + crash reports (off when the build has no google-services.json).
  await FirebaseSetup.init();
  // No API_BASE_URL (e.g. plain `flutter run`): show a clear message on the
  // screen instead of a blank page.
  if (!Env.hasApiBaseUrl) {
    runApp(const MissingConfigApp());
    return;
  }
  // Read the saved language and appearance first, so the very first frame
  // is already right.
  final store = SecureStore();
  String? localeCode;
  String? themeMode;
  try {
    // In parallel: each read is a Keystore round-trip before the first frame.
    final saved = await Future.wait([
      store.readLocaleCode(),
      store.readValue(themeModeStoreKey),
    ]);
    localeCode = saved[0];
    themeMode = saved[1];
  } catch (e, st) {
    AppLogger.e('Could not load device settings', error: e, stackTrace: st);
  }
  runApp(
    ProviderScope(
      retry: noAutoRetry,
      overrides: [
        initialLocaleCodeProvider.overrideWithValue(localeCode),
        initialThemeModeProvider.overrideWithValue(themeMode),
      ],
      child: const SaloraApp(),
    ),
  );
}
