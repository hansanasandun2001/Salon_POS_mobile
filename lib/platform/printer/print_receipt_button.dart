import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/core/printing/receipt_printer.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Text for a [PrintResult] (null = success).
String? printErrorText(AppLocalizations t, PrintResult r) => switch (r) {
  PrintResult.ok => null,
  PrintResult.noPrinter => t.printErrNoPrinter,
  PrintResult.noPermission => t.printErrPermission,
  PrintResult.bluetoothOff => t.printErrBluetoothOff,
  PrintResult.connectFailed => t.printErrConnect,
  PrintResult.writeFailed => t.printErrWrite,
};

/// Prints [build]'s receipt and tells the user how it went (with Retry on
/// failure). Never throws: a printer problem must not stop a sale.
Future<PrintResult> printWithFeedback(
  BuildContext context,
  WidgetRef ref,
  Future<ReceiptDoc> Function() build,
) async {
  final t = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final r = await ref.read(receiptPrinterProvider).print(await build());
  final err = printErrorText(t, r);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(err ?? t.printDone),
        action: err == null || r == PrintResult.noPrinter
            ? null
            : SnackBarAction(
                label: t.printRetry,
                onPressed: () {
                  if (context.mounted) printWithFeedback(context, ref, build);
                },
              ),
      ),
    );
  return r;
}

/// "Print" button for any receipt.
class PrintReceiptButton extends ConsumerStatefulWidget {
  const PrintReceiptButton({super.key, required this.build});

  /// Makes the receipt to print (called on each tap).
  final Future<ReceiptDoc> Function() build;

  @override
  ConsumerState<PrintReceiptButton> createState() => _State();
}

class _State extends ConsumerState<PrintReceiptButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => AppButton(
    label: AppLocalizations.of(context).printPrint,
    icon: Icons.print_outlined,
    variant: AppButtonVariant.secondary,
    isLoading: _busy,
    onPressed: _busy
        ? null
        : () async {
            setState(() => _busy = true);
            await printWithFeedback(context, ref, widget.build);
            if (mounted) setState(() => _busy = false);
          },
  );
}
