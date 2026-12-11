import 'dart:ui' as ui;

import 'package:intl/intl.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';

/// Shop name / address / phone and the Layout Settings header on top.
List<ReceiptBlock> _shopTop(GeneralSettings? shop, LayoutSettings layout) => [
  if (shop != null && shop.name.isNotEmpty)
    RText(shop.name, align: PAlign.center, big: true),
  if (shop != null && shop.address.isNotEmpty)
    RText(shop.address, align: PAlign.center),
  if (shop != null && shop.phone.isNotEmpty)
    RText(shop.phone, align: PAlign.center),
  if (layout.header.isNotEmpty) RText(layout.header, align: PAlign.center),
  const RDivider(),
];

String _when(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : DateFormat('yyyy-MM-dd HH:mm').format(d.toLocal());
}

/// The printed bill: same content as the receipt screen (ReceiptPage).
ReceiptDoc invoiceReceiptDoc(
  AppLocalizations t,
  Invoice inv, {
  GeneralSettings? shop,
  LayoutSettings layout = const LayoutSettings(),
  num change = 0,
  ui.Image? logo,
}) => ReceiptDoc([
  ..._shopTop(shop, layout),
  RRow(t.coInvoiceNumber, inv.number, bold: true),
  if (inv.createdAt.isNotEmpty) RText(_when(inv.createdAt)),
  if (inv.customerName.isNotEmpty) RText(inv.customerName),
  const RDivider(),
  for (final i in inv.items)
    RRow('${i.name} x${i.quantity}', Money.format(i.total)),
  const RDivider(),
  RRow(t.coSubtotal, Money.format(inv.subtotal)),
  if (inv.discount > 0)
    RRow(
      t.coDiscount.replaceAll(' (Rs.)', ''),
      '-${Money.format(inv.discount)}',
    ),
  RRow(t.apptTotal, Money.format(inv.total), bold: true),
  RRow(t.coPaidAmount, Money.format(inv.paid)),
  if (inv.outstanding > 0) RRow(t.coBalance, Money.format(inv.outstanding)),
  if (change > 0) RRow(t.coChange, Money.format(change), bold: true),
  if (inv.isOffline) ...[
    const RGap(),
    RText(t.coOfflineReceiptNote(inv.number)),
  ],
  if (layout.footer.isNotEmpty) ...[
    const RGap(),
    RText(layout.footer, align: PAlign.center),
  ],
], logo: logo);

/// The printed refund slip (same content as RefundReceiptPage).
ReceiptDoc refundReceiptDoc(
  AppLocalizations t, {
  required Invoice invoice,
  required Refund refund,
  required List<RefundLine> lines,
  required String by,
  GeneralSettings? shop,
}) => ReceiptDoc([
  ..._shopTop(shop, const LayoutSettings()),
  RText(t.refundReceiptTitle, align: PAlign.center, big: true),
  RText(t.refundOriginal(invoice.number), align: PAlign.center),
  if (refund.createdAt.isNotEmpty)
    RText(_when(refund.createdAt), align: PAlign.center),
  const RDivider(),
  for (final l in lines)
    RRow('${l.name} x${l.quantity}', Money.format(l.amount)),
  const RDivider(),
  RRow(t.refundAmount, Money.format(refund.amount), bold: true),
  RText('${t.refundReason}: ${refund.reason}'),
  if (by.isNotEmpty) RText(t.refundBy(by)),
]);
