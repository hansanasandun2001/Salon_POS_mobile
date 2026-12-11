import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pos/core/printing/esc_pos.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/core/printing/receipt_image.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Shows the receipt picture exactly as image mode prints it (paper width
/// in dots). Lets the owner check Sinhala / Tamil receipts with no printer.
class ReceiptPreviewPage extends StatefulWidget {
  const ReceiptPreviewPage({super.key, required this.doc, required this.paper});
  final ReceiptDoc doc;
  final PaperSize paper;

  @override
  State<ReceiptPreviewPage> createState() => _State();
}

class _State extends State<ReceiptPreviewPage> {
  late final Future<ui.Image> _image = renderReceipt(widget.doc, widget.paper);

  @override
  void dispose() {
    _image.then((i) => i.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppHeaderBar(
        title: t.printerPreviewTitle,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      body: FutureBuilder<ui.Image>(
        future: _image,
        builder: (context, snap) {
          final img = snap.data;
          if (img == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Center(
              child: FittedBox(
                child: RawImage(image: img, width: img.width.toDouble()),
              ),
            ),
          );
        },
      ),
    );
  }
}
