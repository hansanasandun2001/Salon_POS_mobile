import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/printing/printer_settings.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/platform/printer/print_receipt_button.dart';

/// Prints [build]'s receipt once when it appears, if "Print after every
/// sale" is on and a printer is chosen. Shows nothing.
class AutoPrintOnce extends ConsumerStatefulWidget {
  const AutoPrintOnce({super.key, required this.enabled, required this.build});
  final bool enabled;
  final Future<ReceiptDoc> Function() build;

  @override
  ConsumerState<AutoPrintOnce> createState() => _State();
}

class _State extends ConsumerState<AutoPrintOnce> {
  @override
  void initState() {
    super.initState();
    if (!widget.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final s = await ref.read(printerSettingsProvider.future);
      if (!mounted || !s.autoPrint || !s.hasPrinter) return;
      await printWithFeedback(context, ref, widget.build);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
