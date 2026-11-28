import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/core/utils/logger.dart';

/// Current app language. `null` = follow the phone's language.
/// The choice is saved on the phone and loaded again at start-up.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    try {
      final code = await ref.read(secureStoreProvider).readLocaleCode();
      if (code != null && ref.mounted) state = Locale(code);
    } catch (e, st) {
      // Storage problem: keep the phone's language instead of crashing.
      AppLogger.e('Could not load language', error: e, stackTrace: st);
    }
  }

  void setLocale(Locale locale) {
    state = locale;
    ref.read(secureStoreProvider).saveLocaleCode(locale.languageCode);
  }
}

final localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);
