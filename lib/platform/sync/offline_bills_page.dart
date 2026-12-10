import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/sync/offline_bill_card.dart';
import 'package:pos/platform/sync/sync_providers.dart';

/// Rows with a problem (failed, needs check, synced with a note).
final _problemsProvider = StreamProvider.autoDispose<List<OutboxRow>>((ref) {
  final id = ref.watch(sessionProvider).value?.businessId;
  if (id == null || id.isEmpty) return Stream.value(const []);
  return ref.watch(outboxDaoProvider).watchProblems(id);
});

/// "Offline bills": how many wait, Sync now, and the problems list with
/// Send again / It is on the server / OK / Delete (never-accepted only).
class OfflineBillsPage extends ConsumerWidget {
  const OfflineBillsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final waiting = ref.watch(pendingCountProvider).value ?? 0;
    final online = ref.watch(isOnlineProvider).value ?? true;
    final status = ref.watch(syncRunnerProvider);
    final problems = ref.watch(_problemsProvider).value ?? const [];
    final dao = ref.read(outboxDaoProvider);
    final module = ref.watch(activeModuleProvider);
    final canDelete = ref
        .watch(permissionsProvider)
        .can(PlatformPermissions.deleteUnsentBills);

    Future<void> delete(OutboxRow row) async {
      final ok = await confirmDialog(
        context,
        title: t.syncDeleteTitle,
        message: t.syncDeleteMessage(row.localNumber),
        confirmLabel: t.syncDelete,
      );
      if (ok) await dao.delete(row.id);
    }

    // 1.2.0 offline day: a wrong "It is on the server" tap lost a bill, so
    // the user must confirm the number, amount and time first.
    Future<void> onServer(OutboxRow row) async {
      final amount = module.offlineBillAmount(row);
      final locale = Localizations.localeOf(context).toString();
      final ok = await confirmDialog(
        context,
        title: t.syncOnServerTitle,
        message: t.syncOnServerMessage(
          row.localNumber,
          amount == null ? '-' : Money.format(amount),
          DateFormat.yMMMd(locale).add_jm().format(row.createdAt),
        ),
        confirmLabel: t.syncYesOnServer,
        danger: false,
      );
      if (ok) await dao.markDone(row.id);
    }

    return Scaffold(
      appBar: AppHeaderBar(
        title: t.syncTitle,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(t.syncWaiting(waiting), style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.md),
          if (!online) ...[
            InfoBanner(message: t.syncNeedsInternet, kind: BannerKind.info),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            label: status.running ? t.syncRunning : t.syncNow,
            icon: Icons.sync_rounded,
            isLoading: status.running,
            onPressed: online && waiting > 0 && !status.running
                ? () => ref
                      .read(syncRunnerProvider.notifier)
                      .syncNow(manual: true)
                : null,
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(t.syncProblems, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          if (problems.isEmpty)
            Text(t.syncNoProblems, style: AppTextStyles.bodySmall)
          else
            for (final row in problems) ...[
              OfflineBillCard(
                row: row,
                canDelete: canDelete,
                amount: module.offlineBillAmount(row),
                onView: switch (module.offlineBillView(row)) {
                  final page? => () => pushPage<void>(context, page),
                  null => null,
                },
                onSendAgain: () async {
                  await dao.retry(row.id);
                  await ref
                      .read(syncRunnerProvider.notifier)
                      .syncNow(manual: true);
                },
                onOnServer: () => onServer(row),
                onDismiss: () => dao.dismissWarning(row.id),
                onDelete: () => delete(row),
              ),
              const SizedBox(height: AppSpacing.listGap),
            ],
        ],
      ),
    );
  }
}
