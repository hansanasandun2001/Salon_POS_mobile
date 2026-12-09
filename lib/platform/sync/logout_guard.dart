import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/sync/sync_providers.dart';

/// Before a manual logout: if offline bills are not on the server yet, say so.
/// They are kept on the phone either way (they are sent when this user logs
/// in again), but only someone allowed to ([PlatformPermissions
/// .deleteUnsentBills], the owner by default) may log out before they are
/// sent. Returns true when the logout may go on.
Future<bool> allowLogoutWithUnsent(BuildContext context, WidgetRef ref) async {
  final biz = ref.read(sessionProvider).value?.businessId;
  if (biz == null || biz.isEmpty) return true;
  final count = await ref.read(outboxDaoProvider).unsyncedCount(biz);
  if (count == 0 || !context.mounted) return true;
  final t = AppLocalizations.of(context);
  final mayLeave = ref
      .read(permissionsProvider)
      .can(PlatformPermissions.deleteUnsentBills);
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.cloud_upload_outlined),
      title: Text(t.logoutUnsyncedTitle),
      content: Text(
        mayLeave
            ? t.logoutUnsyncedMessage(count)
            : '${t.logoutUnsyncedMessage(count)}\n\n${t.logoutUnsyncedStaff}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop('cancel'),
          child: Text(t.cancel),
        ),
        if (mayLeave)
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('leave'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(t.logoutAnyway),
          ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop('sync'),
          child: Text(t.syncNow),
        ),
      ],
    ),
  );
  if (choice == 'sync') {
    await ref.read(syncRunnerProvider.notifier).syncNow(manual: true);
    return await ref.read(outboxDaoProvider).unsyncedCount(biz) == 0;
  }
  return choice == 'leave';
}
