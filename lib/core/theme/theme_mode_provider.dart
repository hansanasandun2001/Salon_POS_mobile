import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/core/utils/logger.dart';

/// Saved appearance, read in `main()` before the first frame (no flash).
/// Values: 'light' | 'dark' | 'system'. `null` = never chosen = system.
final initialThemeModeProvider = Provider<String?>((ref) => null);

/// Key in the device settings store (kept after logout: it is the phone's).
const themeModeStoreKey = 'theme_mode';

ThemeMode themeModeFromName(String? name) => switch (name) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

/// Settings → Appearance: Light / Dark / System. Saved on the device.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => themeModeFromName(ref.read(initialThemeModeProvider));

  void set(ThemeMode mode) {
    state = mode;
    ref
        .read(secureStoreProvider)
        .writeValue(themeModeStoreKey, mode.name)
        .catchError((Object e, StackTrace st) {
          AppLogger.e('Could not save theme mode', error: e, stackTrace: st);
        });
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
