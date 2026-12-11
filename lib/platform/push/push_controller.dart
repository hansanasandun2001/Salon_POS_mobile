import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/firebase/firebase_setup.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/router/app_router.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/push/push_target.dart';

/// Push notifications (FCM). Off when Firebase is off (no
/// google-services.json). Started by HomeShell after login:
/// - registers this phone's token for the logged-in user
///   (POST {module}/notifications/device-token), again when it changes;
/// - unregisters it before logout (DELETE, then the token is dropped);
/// - shows pushes that arrive while the app is open, on 3 channels;
/// - a tapped push opens its screen if the user may see it.
class PushController extends Notifier<void> {
  final _local = FlutterLocalNotificationsPlugin();
  final _subs = <StreamSubscription<Object?>>[];
  String? _token;
  bool _started = false;

  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  void build() {
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
    });
    if (!FirebaseSetup.ready) return;
    ref.read(beforeSignOutProvider).add(_unregister);
    ref.listen(sessionProvider.select((s) => s.value?.businessId), (_, id) {
      CrashReports.setBusiness(id);
      if (id != null && id.isNotEmpty) register();
    }, fireImmediately: true);
    Future.microtask(_start);
  }

  String get _path =>
      '${ref.read(activeModuleProvider).apiPrefix}/notifications/device-token';

  AppLocalizations get _t =>
      lookupAppLocalizations(ref.read(localeProvider) ?? const Locale('en'));

  Future<void> _start() async {
    if (_started) return;
    _started = true;
    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (r) {
          final p = r.payload;
          if (p != null) _open(jsonDecode(p) as Map<String, dynamic>);
        },
      );
      final android = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final t = _t;
      for (final c in PushChannel.values) {
        await android?.createNotificationChannel(
          AndroidNotificationChannel(c.name, switch (c) {
            PushChannel.appointments => t.pushChannelAppointments,
            PushChannel.orders => t.pushChannelOrders,
            PushChannel.stock => t.pushChannelStock,
          }, importance: Importance.high),
        );
      }
      _subs
        // Classic FCM token on purpose: the backend stores and sends to it
        // (the new FID "direct send" needs backend work, BACKEND_QUESTIONS 12 C).
        // ignore: deprecated_member_use
        ..add(_fcm.onTokenRefresh.listen((_) => register()))
        ..add(FirebaseMessaging.onMessage.listen(_showForeground))
        ..add(
          FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data)),
        );
      final first = await _fcm.getInitialMessage();
      if (first != null) _open(first.data);
    } catch (e, st) {
      AppLogger.e('push start failed', error: e, stackTrace: st, tag: 'push');
    }
  }

  /// Sends the token if the user allowed notifications. Safe to call often.
  Future<void> register() async {
    if (!FirebaseSetup.ready) return;
    try {
      final s = await _fcm.getNotificationSettings();
      if (s.authorizationStatus != AuthorizationStatus.authorized &&
          s.authorizationStatus != AuthorizationStatus.provisional) {
        return;
      }
      // ignore: deprecated_member_use
      final token = await _fcm.getToken();
      if (token == null || token.isEmpty) return;
      await ref
          .read(apiClientProvider)
          .post<Object?>(_path, data: {'token': token, 'platform': 'android'});
      _token = token;
    } catch (e) {
      // Offline / server down: tried again on the next start or refresh.
      AppLogger.d('push register failed: $e', tag: 'push');
    }
  }

  Future<void> _unregister() async {
    final token = _token;
    _token = null;
    try {
      if (token != null) {
        await ref
            .read(apiClientProvider)
            .delete<Object?>(_path, data: {'token': token});
      }
    } finally {
      // A new token is made at the next login: the old one is dead even if
      // the DELETE above failed.
      // ignore: deprecated_member_use
      await _fcm.deleteToken();
    }
  }

  Future<void> _showForeground(RemoteMessage m) async {
    final n = m.notification;
    if (n == null) return;
    final channel = pushChannelOf(m.data);
    await _local.show(
      id: m.messageId.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.name,
          channel.name,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(m.data),
    );
  }

  void _open(Map<String, dynamic> data) {
    final path = pushRoute(
      data,
      module: ref.read(activeModuleProvider),
      permissions: ref.read(permissionsProvider),
      businessId: ref.read(sessionProvider).value?.businessId,
    );
    if (path != null) ref.read(routerProvider).go(path);
  }
}

final pushControllerProvider = NotifierProvider<PushController, void>(
  PushController.new,
);
