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

  /// Logout: removes tokens + session. Keeps the language choice.
  @override
  Future<void> clear() async {
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
    await _storage.delete(key: _kSession);
  }
}

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());
