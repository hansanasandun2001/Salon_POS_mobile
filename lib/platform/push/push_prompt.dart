import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/firebase/firebase_setup.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/push/push_controller.dart';

/// After login, once per phone: say WHY before Android asks "Allow
/// notifications?" (Android 13+). "Not now" = asked; never asked again.
Future<void> askForPushOnce(BuildContext context, WidgetRef ref) async {
  if (!FirebaseSetup.ready) return;
  const key = 'push.asked';
  final meta = ref.read(metaDaoProvider);
  try {
    if (await meta.get(key) != null) return;
    final fcm = FirebaseMessaging.instance;
    final now = await fcm.getNotificationSettings();
    if (now.authorizationStatus != AuthorizationStatus.authorized) {
      if (!context.mounted) return;
      final t = AppLocalizations.of(context);
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.notifications_active_outlined),
          title: Text(t.pushAskTitle),
          content: Text(t.pushAskMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.pushAskLater),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.pushAskAllow),
            ),
          ],
        ),
      );
      await meta.set(key, '1');
      if (yes != true) return;
      await fcm.requestPermission();
    } else {
      await meta.set(key, '1');
    }
    await ref.read(pushControllerProvider.notifier).register();
  } catch (e, st) {
    AppLogger.e('push prompt failed', error: e, stackTrace: st, tag: 'push');
  }
}
