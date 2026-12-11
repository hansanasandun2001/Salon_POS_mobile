import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';
import 'package:pos/modules/salon/features/checkout/printing/salon_receipt_docs.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:pos/platform/printer/print_receipt_button.dart';
import 'package:pos/platform/shell/role_label.dart';
import 'package:share_plus/share_plus.dart';

/// Refund receipt: "REFUND", original bill number, items, amount, reason and
/// who did it. Share as text or print.
class RefundReceiptPage extends ConsumerWidget {
  const RefundReceiptPage({
    super.key,
    required this.invoice,
    required this.refund,
    required this.lines,
  });

  final Invoice invoice;
  final Refund refund;
  final List<RefundLine> lines;

  /// Plain text of the refund receipt (share, and the printer's text mode).
  static String text(
    AppLocalizations t, {
    required Invoice invoice,
    required Refund refund,
    required List<RefundLine> lines,
    required String by,
  }) {
    final b = StringBuffer()
      ..writeln(t.refundReceiptTitle)
      ..writeln(t.refundOriginal(invoice.number));
    if (refund.createdAt.isNotEmpty) b.writeln(refund.createdAt);
    for (final l in lines) {
      b.writeln('${l.name} x${l.quantity}  ${Money.format(l.amount)}');
    }
    b
      ..writeln('${t.refundAmount}: ${Money.format(refund.amount)}')
      ..writeln('${t.refundReason}: ${refund.reason}');
    if (by.isNotEmpty) b.writeln(t.refundBy(by));
    return b.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final s = ref.watch(sessionProvider).value;
    final by = s == null ? '' : displayName(s);
    final body = text(
      t,
      invoice: invoice,
      refund: refund,
      lines: lines,
      by: by,
    );
    return Scaffold(
      appBar: AppHeaderBar(
        title: t.refundReceiptTitle,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(
            t.refundReceiptTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.title,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: t.coShare,
            variant: AppButtonVariant.secondary,
            onPressed: () => SharePlus.instance.share(ShareParams(text: body)),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrintReceiptButton(
            build: () async => refundReceiptDoc(
              t,
              invoice: invoice,
              refund: refund,
              lines: lines,
              by: by,
              shop: ref.read(generalSettingsProvider).value,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: t.coDone,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
