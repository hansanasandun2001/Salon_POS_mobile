import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_page.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_providers.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

/// On a bill: earlier refunds and the Refund button (`processRefunds`).
class RefundSection extends ConsumerWidget {
  const RefundSection({super.key, required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final history = ref.watch(refundHistoryProvider(invoice.id)).value ?? [];
    final may = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.refundsProcess);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (history.isNotEmpty) ...[
          Text(t.refundHistory, style: AppTextStyles.section),
          for (final r in history)
            Text(
              '${Money.format(r.amount)} · ${r.reason}',
              style: AppTextStyles.bodySmall,
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (may)
          AppButton(
            label: t.refundButton,
            icon: Icons.undo_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                pushPage<void>(context, RefundPage(invoice: invoice)),
          ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
