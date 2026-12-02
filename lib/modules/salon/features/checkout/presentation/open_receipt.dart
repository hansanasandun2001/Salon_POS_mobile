import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/receipt_page.dart';

/// "Print / Share bill" for a saved invoice (appointment card, web order):
/// loads `GET invoices/{id}` behind a small spinner, then opens the receipt
/// page (Share PDF / WhatsApp). Shows the real error on failure.
Future<void> openInvoiceReceipt(
  BuildContext context,
  WidgetRef ref,
  String invoiceId,
) async {
  final nav = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  try {
    final inv = await ref.read(checkoutRepositoryProvider).invoice(invoiceId);
    nav.pop();
    if (context.mounted) {
      await pushPage<void>(context, ReceiptPage(invoice: inv));
    }
  } catch (e) {
    nav.pop();
    if (context.mounted) AppSnack.error(context, e);
  }
}
