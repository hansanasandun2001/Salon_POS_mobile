import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/printing/esc_pos.dart';
import 'package:pos/core/printing/printer_settings.dart';
import 'package:pos/core/printing/printer_transport.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/printer/print_receipt_button.dart';
import 'package:pos/platform/printer/receipt_preview_page.dart';

/// Paired printers (asks for "Nearby devices" first). Refreshed by hand.
final _pairedProvider = FutureProvider.autoDispose<List<PairedPrinter>>((
  ref,
) async {
  final tr = ref.watch(printerTransportProvider);
  if (!await tr.askPermission()) return const [];
  return tr.paired();
});

/// Settings > Printer (this phone): printer, paper width, auto print,
/// copies, picture mode, Test print and Preview.
class PrinterSettingsPage extends ConsumerWidget {
  const PrinterSettingsPage({super.key});

  /// Small receipt in the app language (Sinhala / Tamil = picture mode).
  static ReceiptDoc testDoc(AppLocalizations t, PrinterSettings s) =>
      ReceiptDoc([
        RText(t.printerTitle, align: PAlign.center, big: true),
        const RGap(),
        RText(t.printerTestText),
        const RDivider(),
        RRow(t.printerPaper, s.paper == PaperSize.mm58 ? '58 mm' : '80 mm'),
        RRow(t.printerCopies, '${s.copies}'),
        const RDivider(),
        RText(
          DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
          align: PAlign.center,
        ),
      ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final s = ref.watch(printerSettingsProvider).value;
    final paired = ref.watch(_pairedProvider);
    if (s == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    void save(PrinterSettings n) =>
        ref.read(printerSettingsProvider.notifier).save(n);

    return Scaffold(
      appBar: AppHeaderBar(
        title: t.printerTitle,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.printerChoose, style: AppTextStyles.section),
              ),
              TextButton.icon(
                onPressed: () => ref.invalidate(_pairedProvider),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(t.printerRefresh),
              ),
            ],
          ),
          Text(t.printerPairHelp, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: paired.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => _note(t.printerNoPaired),
              data: (list) => list.isEmpty
                  ? _note(s.hasPrinter ? s.name : t.printerNoPaired)
                  : RadioGroup<String>(
                      groupValue: s.address,
                      onChanged: (a) {
                        final p = list.firstWhere((p) => p.address == a);
                        save(s.copyWith(address: p.address, name: p.name));
                      },
                      child: Column(
                        children: [
                          for (final p in list)
                            RadioListTile<String>(
                              value: p.address,
                              title: Text(p.name.isEmpty ? p.address : p.name),
                              subtitle: Text(p.address),
                              secondary: const Icon(Icons.print_outlined),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(t.printerPaper, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<PaperSize>(
            segments: [
              ButtonSegment(value: PaperSize.mm58, label: Text(t.printer58)),
              ButtonSegment(value: PaperSize.mm80, label: Text(t.printer80)),
            ],
            selected: {s.paper},
            onSelectionChanged: (v) => save(s.copyWith(paper: v.first)),
          ),
          const SizedBox(height: AppSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.printerAutoPrint),
            value: s.autoPrint,
            onChanged: (v) => save(s.copyWith(autoPrint: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.printerAlwaysImage),
            subtitle: Text(t.printerAlwaysImageSub),
            value: s.alwaysImage,
            onChanged: (v) => save(s.copyWith(alwaysImage: v)),
          ),
          Row(
            children: [
              Expanded(child: Text(t.printerCopies, style: AppTextStyles.body)),
              IconButton(
                tooltip: '-',
                onPressed: s.copies > 1
                    ? () => save(s.copyWith(copies: s.copies - 1))
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('${s.copies}', style: AppTextStyles.section),
              IconButton(
                tooltip: '+',
                onPressed: s.copies < 3
                    ? () => save(s.copyWith(copies: s.copies + 1))
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          AppButton(
            label: t.printerTest,
            icon: Icons.print_outlined,
            onPressed: s.hasPrinter
                ? () =>
                      printWithFeedback(context, ref, () async => testDoc(t, s))
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: t.printerPreview,
            variant: AppButtonVariant.secondary,
            onPressed: () => pushPage<void>(
              context,
              ReceiptPreviewPage(doc: testDoc(t, s), paper: s.paper),
            ),
          ),
        ],
      ),
    );
  }

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Text(text, style: AppTextStyles.bodySmall),
  );
}
