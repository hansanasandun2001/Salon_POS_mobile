import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:pos/core/utils/logger.dart';

/// Firebase (push + crash reports). Works only when the build had
/// android/app/google-services.json (docs/FIREBASE_SETUP.md); without it
/// [ready] stays false and the app runs normally with both features off.
class FirebaseSetup {
  FirebaseSetup._();

  static bool _ready = false;
  static bool get ready => _ready;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (e) {
      AppLogger.d('Firebase off (no google-services.json): $e', tag: 'fb');
      return;
    }
    await CrashReports._init();
  }
}

/// Crash reports to Firebase Crashlytics: release builds only, crashes only
/// (no log lines: they could hold customer data), no names / phones /
/// e-mails. Only a hashed business id, so crashes of one salon can be
/// grouped.
class CrashReports {
  CrashReports._();

  static Future<void> _init() async {
    final c = FirebaseCrashlytics.instance;
    await c.setCrashlyticsCollectionEnabled(kReleaseMode);
    if (!kReleaseMode) return;
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      c.recordFlutterFatalError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      c.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Business of the logged-in user (null = logged out).
  static Future<void> setBusiness(String? businessId) async {
    if (!FirebaseSetup.ready) return;
    await FirebaseCrashlytics.instance.setUserIdentifier(
      businessId == null || businessId.isEmpty ? '' : hashId(businessId),
    );
  }

  /// Hidden dev button: proves crash reports arrive. false = Firebase off.
  static bool testCrash() {
    if (!FirebaseSetup.ready) return false;
    FirebaseCrashlytics.instance.crash();
    return true;
  }

  /// FNV-1a (32 bit) hex: the same id gives the same short code; the real
  /// id cannot be read back from it.
  @visibleForTesting
  static String hashId(String id) {
    var h = 0x811C9DC5;
    for (final c in id.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }
}
