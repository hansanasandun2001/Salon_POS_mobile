import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_section.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/printing/print_logo.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/modules/salon/features/checkout/printing/salon_receipt_docs.dart';
import 'package:pos/platform/printer/auto_print_once.dart';
import 'package:pos/platform/printer/print_receipt_button.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/media_url.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/receipt_pdf_button.dart';
import 'package:pos/modules/salon/features/settings/data/settings_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Receipt shown after a sale: items, totals, share / WhatsApp.
class ReceiptPage extends ConsumerWidget {
  const ReceiptPage({
    super.key,
    required this.invoice,
    this.change = 0,
    this.fromPos = false,
  });

  final Invoice invoice;

  /// Overpayment the cashier must hand back (known only on this phone).
  final num change;

  /// Opened by the POS Terminal: the last button starts a new sale.
  final bool fromPos;

  /// Plain-text receipt for sharing (built on the phone like the web does).
  /// The header / footer notes come from Layout Settings. No PDF link in it
  /// (web change C12).
  String text(
    AppLocalizations t, [
    LayoutSettings layout = const LayoutSettings(),
  ]) {
    final b = StringBuffer();
    if (layout.header.isNotEmpty) b.writeln(layout.header);
    b
      ..writeln('${t.coInvoiceNumber} ${invoice.number}')
      ..writeln();
    for (final i in invoice.items) {
      b.writeln('${i.name} x${i.quantity}  ${Money.format(i.total)}');
    }
    b
      ..writeln()
      ..writeln('${t.coSubtotal}: ${Money.format(invoice.subtotal)}');
    if (invoice.discount > 0) {
      b.writeln(
        '${t.coDiscount.replaceAll(' (Rs.)', '')}: ${Money.format(invoice.discount)}',
      );
    }
    b.writeln('${t.apptTotal}: ${Money.format(invoice.total)}');
    if (layout.footer.isNotEmpty) {
      b
        ..writeln()
        ..writeln(layout.footer);
    }
    return b.toString();
  }

  /// Sri Lanka: strip non-digits, leading 0 → 94 (docs/WEB_REFERENCE.md §0).
  static String? whatsappNumber(String phone) {
    var d = phone.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return null;
    if (d.startsWith('0')) d = '94${d.substring(1)}';
    if (!d.startsWith('94')) d = '94$d';
    return d;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    // Layout Settings (saved on the backend). If they cannot be read the
    // receipt still works with the defaults.
    final layout =
        ref.watch(layoutSettingsProvider).value ?? const LayoutSettings();
    final logo = layout.showLogo
        ? resolveMediaUrl(
            ref.watch(generalSettingsProvider).value?.logoUrl ?? '',
          )
        : '';
    final gap = layout.compact ? 0.0 : AppSpacing.xs;
    final status = invoice.paymentStatus.toLowerCase();
    final wa = whatsappNumber(invoice.customerPhone);
    final shop = ref.watch(generalSettingsProvider).value;

    // The printed bill (1.2.0): settings may still be loading right after
    // a sale, so wait a little for them (never long).
    Future<ReceiptDoc> printDoc() async {
      Future<T?> soon<T>(Future<T> f) => f
          .timeout(const Duration(seconds: 3))
          .then<T?>((v) => v, onError: (_) => null);
      final lay = await soon(ref.read(layoutSettingsProvider.future)) ?? layout;
      final gen = await soon(ref.read(generalSettingsProvider.future)) ?? shop;
      final img = lay.showLogo
          ? await loadPrintLogo(resolveMediaUrl(gen?.logoUrl ?? ''))
          : null;
      return invoiceReceiptDoc(
        t,
        invoice,
        shop: gen,
        layout: lay,
        change: change,
        logo: img,
      );
    }

    return Scaffold(
      appBar: AppHeaderBar(title: t.coReceipt),
      // Success view: back = start a new sale as well.
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          AutoPrintOnce(enabled: fromPos, build: printDoc),
          if (invoice.isOffline) ...[
            InfoBanner(
              message: t.coOfflineReceiptNote(invoice.number),
              kind: BannerKind.info,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (logo.isNotEmpty)
            Center(
              child: Image.network(
                logo,
                height: 56,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (layout.header.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(layout.header, textAlign: TextAlign.center),
            ),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 56,
                  color: AppColors.success,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${t.coInvoiceNumber} ${invoice.number}',
                  style: AppTextStyles.section,
                ),
                const SizedBox(height: AppSpacing.xs),
                StatusChip(
                  label: status == 'partial'
                      ? t.coPartialStatus
                      : (status == 'unpaid'
                            ? t.coUnpaidStatus
                            : t.coPaidStatus),
                  kind: status == 'paid' || status.isEmpty
                      ? StatusKind.success
                      : StatusKind.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final i in invoice.items)
            Padding(
              padding: EdgeInsets.symmetric(vertical: gap),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${i.name} × ${i.quantity}',
                      style: AppTextStyles.body,
                    ),
                  ),
                  Text(Money.format(i.total)),
                ],
              ),
            ),
          const Divider(),
          _row(t.coSubtotal, Money.format(invoice.subtotal)),
          if (invoice.discount > 0)
            _row(
              t.coDiscount.replaceAll(' (Rs.)', ''),
              '-${Money.format(invoice.discount)}',
            ),
          _row(t.apptTotal, Money.format(invoice.total), bold: true),
          _row(t.coPaidAmount, Money.format(invoice.paid)),
          if (invoice.outstanding > 0)
            _row(t.coBalance, Money.format(invoice.outstanding)),
          if (change > 0) _row(t.coChange, Money.format(change), bold: true),
          if (layout.footer.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(layout.footer, textAlign: TextAlign.center),
            ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: t.coShare,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                SharePlus.instance.share(ShareParams(text: text(t, layout))),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrintReceiptButton(build: printDoc),
          // Refunds (1.2.0): hidden until the backend confirms item refunds.
          if (Env.refundsEnabled &&
              !invoice.isOffline &&
              invoice.id.isNotEmpty) ...[
            RefundSection(invoice: invoice),
          ],
          // The server PDF exists only after sync (offline: share as text).
          if (invoice.id.isNotEmpty && !invoice.isOffline) ...[
            const SizedBox(height: AppSpacing.sm),
            ReceiptPdfButton(invoice: invoice),
          ],
          if (wa != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: t.coWhatsApp,
              variant: AppButtonVariant.secondary,
              onPressed: () => launchUrl(
                Uri.parse(
                  'https://wa.me/$wa?text=${Uri.encodeComponent(text(t, layout))}',
                ),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: fromPos ? t.coNewSale : t.coDone,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: bold ? AppTextStyles.section : AppTextStyles.body,
          ),
        ),
        Text(value, style: bold ? AppTextStyles.section : AppTextStyles.body),
      ],
    ),
  );
}
