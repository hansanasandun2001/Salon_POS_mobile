import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current app language. `null` = follow the phone's language.
/// TODO(session task): save the choice in SecureStore so it survives restart.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  void setLocale(Locale? locale) => state = locale;
}

final localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);
