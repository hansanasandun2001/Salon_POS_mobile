import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/printing/esc_pos.dart';
import 'package:pos/core/printing/printer_settings.dart';
import 'package:pos/core/printing/printer_transport.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/core/printing/receipt_image.dart';
import 'package:pos/core/utils/logger.dart';

/// How a print ended. Never an exception: printing must never block a sale.
enum PrintResult {
  ok,
  noPrinter,
  noPermission,
  bluetoothOff,
  connectFailed,
  writeFailed,
}

/// Prints a [ReceiptDoc] on the chosen printer: text mode when all text is
/// English, image mode otherwise (Sinhala / Tamil), [PrinterSettings.copies]
/// times.
class ReceiptPrinter {
  ReceiptPrinter(this._transport, this._settings);
  final PrinterTransport _transport;
  final Future<PrinterSettings> Function() _settings;

  bool _busy = false;

  /// The bytes for [doc] (also used by the tests).
  static Future<Uint8List> bytesFor(ReceiptDoc doc, PrinterSettings s) =>
      !s.alwaysImage && doc.isAscii
      ? Future.value(receiptAsText(doc, s.paper))
      : receiptAsImage(doc, s.paper);

  Future<PrintResult> print(ReceiptDoc doc) async {
    if (_busy) return PrintResult.ok; // a second tap while printing
    _busy = true;
    try {
      final s = await _settings();
      if (!s.hasPrinter) return PrintResult.noPrinter;
      if (!await _transport.askPermission()) return PrintResult.noPermission;
      if (!await _transport.bluetoothOn()) return PrintResult.bluetoothOff;
      if (!await _transport.connect(s.address)) {
        return PrintResult.connectFailed;
      }
      final bytes = await bytesFor(doc, s);
      for (var i = 0; i < s.copies; i++) {
        if (!await _transport.write(bytes)) return PrintResult.writeFailed;
      }
      return PrintResult.ok;
    } catch (e, st) {
      AppLogger.e('print failed', error: e, stackTrace: st, tag: 'printer');
      return PrintResult.writeFailed;
    } finally {
      _busy = false;
    }
  }
}

final receiptPrinterProvider = Provider<ReceiptPrinter>(
  (ref) => ReceiptPrinter(
    ref.watch(printerTransportProvider),
    () => ref.read(printerSettingsProvider.future),
  ),
);
