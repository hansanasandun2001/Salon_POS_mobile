import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:share_plus/share_plus.dart';

/// "Share PDF": downloads the invoice PDF from the backend and opens the
/// share sheet. Shows the real error when the download fails (no fake PDF).
class ReceiptPdfButton extends ConsumerStatefulWidget {
  const ReceiptPdfButton({super.key, required this.invoice});

  final Invoice invoice;

  @override
  ConsumerState<ReceiptPdfButton> createState() => _ReceiptPdfButtonState();
}

class _ReceiptPdfButtonState extends ConsumerState<ReceiptPdfButton> {
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      // The template saved in Layout Settings (modern if it cannot be read).
      final template =
          ref.read(layoutSettingsProvider).value?.template ?? 'modern';
      final bytes = await CheckoutRepository(ref.read(apiClientProvider))
          .invoicePdf(widget.invoice.id, template: template);
      final dir = await getTemporaryDirectory();
      final name = widget.invoice.number.isEmpty
          ? 'invoice'
          : widget.invoice.number;
      final file = await File('${dir.path}/$name.pdf').writeAsBytes(bytes);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: AppLocalizations.of(context).coSharePdf,
    variant: AppButtonVariant.secondary,
    isLoading: _busy,
    onPressed: _busy ? null : _share,
  );
}
