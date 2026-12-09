import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/state/deferred_start.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/modules/salon/features/settings/presentation/notification_settings_page.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';

/// One notification (docs/WEB_REFERENCE.md §3.10).
class AppNotification {
  const AppNotification({
    required this.id,
    this.type = 'system',
    this.title = '',
    this.message = '',
    this.timestamp = '',
    this.read = false,
    this.link = '',
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final String timestamp;
  final bool read;

  /// A web path from the backend (e.g. `/appointments`). Opened through
  /// [mapNotificationLink]; empty = nothing to open.
  final String link;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: J.str(j, ['id']),
    type: J.str(j, ['type'], 'system'),
    title: J.str(j, ['title']),
    message: J.str(j, ['message']),
    timestamp: J.str(j, ['timestamp']),
    read: J.boolean(j, ['read']),
    link: J.str(j, ['link']),
  );

  IconData get icon => switch (type) {
    'booking' => Icons.event_rounded,
    'stock' => Icons.inventory_2_outlined,
    'payment' => Icons.payments_outlined,
    _ => Icons.info_outline_rounded,
  };
}

class NotificationBox {
  const NotificationBox(this.items, this.unread);
  final List<AppNotification> items;
  final int unread;
}

class NotificationsRepository {
  const NotificationsRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/notifications';

  Future<NotificationBox> list() async {
    final raw = await _client.get<Map<String, dynamic>>(_base);
    final items = J.list(raw, ['items']).map(AppNotification.fromJson).toList();
    return NotificationBox(
      items,
      J.integer(raw, ['unread_count'], items.where((n) => !n.read).length),
    );
  }

  Future<void> markRead(String id) => _client.post<dynamic>('$_base/$id/read');
  Future<void> markAllRead() => _client.post<dynamic>('$_base/read-all');

  /// Real delete (backend, web change C1).
  Future<void> remove(String id) => _client.delete<dynamic>('$_base/$id');

  /// Real "clear all".
  Future<void> clearAll() => _client.delete<dynamic>('$_base/clear');
}

/// Turns a web `link` into an app route (null = not openable in the app).
/// Only the first path part matters; query strings are ignored.
String? mapNotificationLink(String link) {
  final path = link.trim().split('?').first.split('#').first;
  if (path.isEmpty) return null;
  const map = {
    '/dashboard': '/salon/dashboard',
    '/appointments': '/salon/appointments',
    '/checkout': '/salon/checkout',
    '/services': '/salon/services',
    '/customers': '/salon/customers',
    '/staff': '/salon/staff',
    '/products': '/salon/products',
    '/ledger': '/salon/ledger/income',
    '/ledger/income': '/salon/ledger/income',
    '/ledger/expenses': '/salon/ledger/expenses',
    '/ledger/transactions': '/salon/ledger/transactions',
    '/packages': '/salon/packages',
    '/settings': '/salon/settings',
  };
  final clean = path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  if (map.containsKey(clean)) return map[clean];
  // Deep links such as /appointments/<id>: open the list.
  final first = '/${clean.split('/').where((p) => p.isNotEmpty).first}';
  return map[first];
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(apiClientProvider)),
);

/// How often the bell checks for new notifications (same as the web: 45 s).
const Duration notificationPollEvery = Duration(seconds: 45);

final notificationsProvider = FutureProvider.autoDispose<NotificationBox>((
  ref,
) async {
  // Refresh quietly: the old list stays on screen while the new one loads.
  final timer = Timer.periodic(
    notificationPollEvery,
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  // At app start the Dashboard's calls go first.
  await ref.watch(deferredStartProvider.future);
  return ref.watch(notificationsRepositoryProvider).list();
});

/// Unread count for the header bell badge (0 while loading / on error).
final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).value?.unread ?? 0,
);

/// Header bell page. Tap a row to mark it read; "Mark all" in the app bar.
/// Real remove, clear all, mark read / all read; tap opens the `link`.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(notificationsProvider);
    final repo = ref.read(notificationsRepositoryProvider);

    Future<void> run(Future<void> Function() a) async {
      try {
        await a();
        ref.invalidate(notificationsProvider);
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(t.notifTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        actions: [
          if ((async.value?.unread ?? 0) > 0)
            TextButton(
              onPressed: () => run(() async {
                await repo.markAllRead();
                if (context.mounted) AppSnack.success(context, t.commonSaved);
              }),
              child: Text(t.notifMarkAll),
            ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'clear') {
                if (!await confirmDialog(
                  context,
                  title: t.notifClearAll,
                  message: t.notifClearConfirm,
                  confirmLabel: t.notifClearAll,
                )) {
                  return;
                }
                await run(() async {
                  await repo.clearAll();
                  if (context.mounted) {
                    AppSnack.success(context, t.commonDeleted);
                  }
                });
              } else if (v == 'settings') {
                pushPage<void>(context, const NotificationSettingsPage());
              }
            },
            itemBuilder: (_) => [
              if ((async.value?.items.isNotEmpty ?? false))
                PopupMenuItem(value: 'clear', child: Text(t.notifClearAll)),
              if (ref
                  .read(permissionsProvider)
                  .can(SalonPermissions.staffManage))
                PopupMenuItem(
                  value: 'settings',
                  child: Text(t.settingsNotifications),
                ),
            ],
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: errorText(context, e),
          retryLabel: t.retry,
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (box) {
          final shown = _unreadOnly
              ? box.items.where((n) => !n.read).toList()
              : box.items;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(t.notifTabAll('${box.items.length}')),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(t.notifTabUnread('${box.unread}')),
                      ),
                    ],
                    selected: {_unreadOnly},
                    onSelectionChanged: (s) =>
                        setState(() => _unreadOnly = s.first),
                  ),
                ),
              ),
              Expanded(child: _list(t, box, shown, run, repo)),
            ],
          );
        },
      ),
    );
  }

  Widget _list(
    AppLocalizations t,
    NotificationBox box,
    List<AppNotification> shown,
    Future<void> Function(Future<void> Function()) run,
    NotificationsRepository repo,
  ) {
    return shown.isEmpty
        ? EmptyView(
            icon: Icons.notifications_none_rounded,
            title: box.items.isEmpty ? t.notifNone : t.notifNoUnread,
            message: box.items.isEmpty ? t.notifNoneMessage : null,
          )
        : RefreshIndicator(
            onRefresh: () async => ref.refresh(notificationsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              itemCount: shown.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) {
                final n = shown[i];
                return AppCard(
                  onTap: () async {
                    if (!n.read) await run(() => repo.markRead(n.id));
                    final route = mapNotificationLink(n.link);
                    if (route != null && mounted) context.go(route);
                  },
                  color: n.read ? AppColors.surface : AppColors.petal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(n.icon, color: AppColors.onPetal),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: n.read
                                    ? FontWeight.w400
                                    : FontWeight.w700,
                              ),
                            ),
                            Text(n.message, style: AppTextStyles.bodySmall),
                            if (mapNotificationLink(n.link) != null)
                              Text(
                                t.notifView,
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.rose,
                                ),
                              ),
                            Text(
                              n.timestamp.length >= 16
                                  ? n.timestamp
                                        .substring(0, 16)
                                        .replaceAll('T', ' ')
                                  : n.timestamp,
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: t.commonDelete,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => run(() async {
                          await repo.remove(n.id);
                          if (mounted) {
                            AppSnack.success(context, t.commonDeleted);
                          }
                        }),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
  }
}
