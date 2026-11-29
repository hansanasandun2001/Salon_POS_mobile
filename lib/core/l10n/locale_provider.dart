import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/core/utils/logger.dart';

/// Saved language code, read in `main()` BEFORE the first screen is drawn
/// (so the app never flashes the wrong language). `null` = first run.
final initialLocaleCodeProvider = Provider<String?>((ref) => null);

/// Current app language. `null` = the user has never chosen one (first run).
/// The choice is saved on the phone and applied instantly.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.read(initialLocaleCodeProvider);
    return code == null ? null : Locale(code);
  }

  void setLocale(Locale locale) {
    state = locale;
    ref
        .read(secureStoreProvider)
        .saveLocaleCode(locale.languageCode)
        .catchError((Object e, StackTrace st) {
          AppLogger.e('Could not save language', error: e, stackTrace: st);
        });
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
