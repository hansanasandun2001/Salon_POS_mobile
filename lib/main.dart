import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/app.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/config/missing_config_app.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/core/theme/theme_mode_provider.dart';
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
  // Read the saved language and appearance first, so the very first frame
  // is already right.
  final store = SecureStore();
  String? localeCode;
  String? themeMode;
  try {
    localeCode = await store.readLocaleCode();
    themeMode = await store.readValue(themeModeStoreKey);
  } catch (e, st) {
    AppLogger.e('Could not load device settings', error: e, stackTrace: st);
  }
  runApp(
    ProviderScope(
      overrides: [
        initialLocaleCodeProvider.overrideWithValue(localeCode),
        initialThemeModeProvider.overrideWithValue(themeMode),
      ],
      child: const SaloraApp(),
    ),
  );
}
