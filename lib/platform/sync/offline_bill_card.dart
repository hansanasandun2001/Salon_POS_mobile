import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/tables.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Warning codes a module may put on a synced row (see salon checkout).
const _warnStock = 'stock_negative';
const _warnPrice = 'price_changed';

/// One offline bill with a problem: number, time, status, reason, actions.
class OfflineBillCard extends StatelessWidget {
  const OfflineBillCard({
    super.key,
    required this.row,
    required this.canDelete,
    this.amount,
    this.onView,
    required this.onSendAgain,
    required this.onOnServer,
    required this.onDismiss,
    required this.onDelete,
  });

  final OutboxRow row;
  final bool canDelete;

  /// Bill total (null = unknown), so the right bill is checked on the web.
  final num? amount;
  final VoidCallback? onView;
  final VoidCallback onSendAgain;
  final VoidCallback onOnServer;
  final VoidCallback onDismiss;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final (label, kind) = switch (row.status) {
      OutboxStatus.failed => (t.syncStatusFailed, StatusKind.error),
      OutboxStatus.needsCheck => (t.syncStatusCheck, StatusKind.warning),
      _ => (t.syncStatusWarning, StatusKind.info),
    };
    final reason = switch (row.status) {
      OutboxStatus.needsCheck => t.syncCheckHelp,
      OutboxStatus.failed => row.lastError ?? '',
      _ => [
        if (row.warning?.contains(_warnStock) ?? false) t.syncWarnStock,
        if (row.warning?.contains(_warnPrice) ?? false) t.syncWarnPrice,
      ].join('\n'),
    };
    final muted = AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.localNumber,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusChip(label: label, kind: kind),
              ],
            ),
            Text(
              [
                if (amount != null) Money.format(amount!),
                DateFormat.yMMMd(locale).add_jm().format(row.createdAt),
              ].join(' · '),
              style: muted,
            ),
            if (row.serverNumber != null)
              Text(t.syncServerNumber(row.serverNumber!), style: muted),
            if (reason.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(reason, style: AppTextStyles.bodySmall),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                if (onView != null)
                  TextButton(onPressed: onView, child: Text(t.syncViewBill)),
                if (row.status == OutboxStatus.done)
                  TextButton(onPressed: onDismiss, child: Text(t.syncOk))
                else ...[
                  TextButton(
                    onPressed: onSendAgain,
                    child: Text(t.syncSendAgain),
                  ),
                  if (row.status == OutboxStatus.needsCheck)
                    TextButton(
                      onPressed: onOnServer,
                      child: Text(t.syncOnServer),
                    ),
                  // Only bills the server never accepted may be deleted.
                  if (row.status == OutboxStatus.failed && canDelete)
                    TextButton(
                      onPressed: onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: Text(t.syncDelete),
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
