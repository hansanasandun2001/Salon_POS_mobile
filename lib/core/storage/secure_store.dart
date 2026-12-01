import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/network/token_store.dart';
import 'package:pos/core/utils/logger.dart';

/// Encrypted phone storage for tokens and the session (who + permissions).
class SecureStore implements TokenStore {
  SecureStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';
  static const _kSession = 'session';
  static const _kLocale = 'locale';
  // 'on' / 'off'. Missing = the user was never asked. Only a flag: the
  // password is never stored, the refresh token is the credential.
  static const _kBiometric = 'biometric_login';

  @override
  Future<String?> readAccessToken() => _storage.read(key: _kAccess);

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _kRefresh);

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _kAccess, value: accessToken);
    await _storage.write(key: _kRefresh, value: refreshToken);
  }

  Future<void> saveSession(Session session) =>
      _storage.write(key: _kSession, value: jsonEncode(session.toJson()));

  Future<Session?> readSession() async {
    final text = await _storage.read(key: _kSession);
    if (text == null) return null;
    try {
      return Session.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (e, st) {
      // Corrupt data: treat as logged out instead of crashing at start-up.
      AppLogger.e('Bad stored session', error: e, stackTrace: st, tag: 'store');
      return null;
    }
  }

  Future<String?> readLocaleCode() => _storage.read(key: _kLocale);

  Future<void> saveLocaleCode(String code) =>
      _storage.write(key: _kLocale, value: code);

  /// `true` = on, `false` = the user said no, `null` = never asked.
  Future<bool?> readBiometricChoice() async {
    final v = await _storage.read(key: _kBiometric);
    return v == null ? null : v == 'on';
  }

  Future<void> saveBiometricChoice(bool on) =>
      _storage.write(key: _kBiometric, value: on ? 'on' : 'off');

  /// Forget the biometric choice (never asked again state).
  Future<void> saveBiometricChoiceReset() =>
      _storage.delete(key: _kBiometric);

  /// Device-only settings (idle lock time, staff policies). They are not
  /// secrets, but secure storage is the one local store we already have.
  /// Kept after logout (they belong to the phone, not the session).
  Future<String?> readValue(String key) => _storage.read(key: 'pref_$key');

  Future<void> writeValue(String key, String value) =>
      _storage.write(key: 'pref_$key', value: value);

  /// Logout: removes tokens + session + biometric choice. Keeps the language.
  @override
  Future<void> clear() async {
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
    await _storage.delete(key: _kSession);
    await _storage.delete(key: _kBiometric);
  }
}

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());
