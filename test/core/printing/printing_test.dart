import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/printing/esc_pos.dart';
import 'package:pos/core/printing/printer_settings.dart';
import 'package:pos/core/printing/printer_transport.dart';
import 'package:pos/core/printing/receipt_doc.dart';
import 'package:pos/core/printing/receipt_image.dart';
import 'package:pos/core/printing/receipt_printer.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/printing/salon_receipt_docs.dart';

class _Fake implements PrinterTransport {
  bool permission = true, on = true, connects = true, writes = true;
  final sent = <List<int>>[];
  @override
  Future<bool> askPermission() async => permission;
  @override
  Future<bool> bluetoothOn() async => on;
  @override
  Future<List<PairedPrinter>> paired() async => const [];
  @override
  Future<bool> connect(String address) async => connects;
  @override
  Future<bool> write(List<int> bytes) async {
    if (writes) sent.add(bytes);
    return writes;
  }

  @override
  Future<void> disconnect() async {}
}

const _printer = PrinterSettings(address: 'AA:BB', name: 'P58', copies: 2);
const _doc = ReceiptDoc([RText('Salon'), RRow('Cut x1', 'Rs. 1,500.00')]);

bool _startsWith(List<int> b, List<int> p) => _indexOf(b, p) == 0;

int _indexOf(List<int> b, List<int> p) {
  for (var i = 0; i + p.length <= b.length; i++) {
    var ok = true;
    for (var j = 0; j < p.length && ok; j++) {
      ok = b[i + j] == p[j];
    }
    if (ok) return i;
  }
  return -1;
}

void main() {
  group('text mode', () {
    test('row fits the paper: 32 / 48 columns', () {
      expect(textRow('Cut x1', 'Rs. 1,500.00', 32).single.length, 32);
      expect(textRow('Cut x1', 'Rs. 1,500.00', 48).single.length, 48);
    });

    test('long item name wraps, price on the last line', () {
      final l = textRow(
        'Hair colour and treatment long name x1',
        'Rs. 9,000.00',
        32,
      );
      expect(l.length, greaterThan(1));
      expect(l.last, endsWith('Rs. 9,000.00'));
      expect(l.every((s) => s.length <= 32), isTrue);
    });

    test('init, text, cut; Sinhala letters never sent as text', () {
      final b = receiptAsText(_doc, PaperSize.mm58);
      expect(_startsWith(b, [0x1B, 0x40]), isTrue);
      expect(_indexOf(b, 'Salon'.codeUnits), greaterThan(0));
      expect(_indexOf(b, [0x1D, 0x56, 0x42, 0x00]), greaterThan(0));
      expect(EscPos().text('සලූන්').bytes.every((c) => c == 0x3F), isTrue);
    });
  });

  test('ASCII check: English text mode, Sinhala / Tamil picture mode', () {
    expect(_doc.isAscii, isTrue);
    expect(const ReceiptDoc([RText('මුළු එකතුව')]).isAscii, isFalse);
    expect(const ReceiptDoc([RRow('மொத்தம்', '1')]).isAscii, isFalse);
  });

  test('monochrome + raster: dark = 1 bit, header has width / height', () {
    // 8x2 picture: first pixel black, rest white.
    final rgba = Uint8List(8 * 2 * 4)..fillRange(0, 8 * 2 * 4, 255);
    rgba.setRange(0, 4, [0, 0, 0, 255]);
    final bits = monochrome(rgba, 8, 2);
    expect(bits, [0x80, 0x00]);
    final b = (EscPos()..raster(bits, 1)).bytes;
    expect(b.sublist(0, 8), [0x1D, 0x76, 0x30, 0x00, 1, 0, 2, 0]);
  });

  test('settings JSON round trip, copies kept within 1-3', () {
    final s = PrinterSettings.fromJson(
      _printer.copyWith(paper: PaperSize.mm80, autoPrint: true).toJson(),
    );
    expect(s.paper, PaperSize.mm80);
    expect(s.autoPrint, isTrue);
    expect(s.copies, 2);
    expect(_printer.copyWith(copies: 9).copies, 3);
  });

  group('ReceiptPrinter', () {
    late _Fake fake;
    ReceiptPrinter printer([PrinterSettings s = _printer]) =>
        ReceiptPrinter(fake, () async => s);
    setUp(() => fake = _Fake());

    test('prints each copy in text mode', () async {
      expect(await printer().print(_doc), PrintResult.ok);
      expect(fake.sent.length, 2);
    });

    test('clear result for each problem (never throws)', () async {
      expect(
        await printer(const PrinterSettings()).print(_doc),
        PrintResult.noPrinter,
      );
      fake.permission = false;
      expect(await printer().print(_doc), PrintResult.noPermission);
      fake
        ..permission = true
        ..on = false;
      expect(await printer().print(_doc), PrintResult.bluetoothOff);
      fake
        ..on = true
        ..connects = false;
      expect(await printer().print(_doc), PrintResult.connectFailed);
      fake
        ..connects = true
        ..writes = false;
      expect(await printer().print(_doc), PrintResult.writeFailed);
    });
  });

  testWidgets('Sinhala bill prints as a picture of the paper width', (
    tester,
  ) async {
    final t = lookupAppLocalizations(const Locale('si'));
    const inv = Invoice(
      id: 'i1',
      number: 'INV-2026-0005',
      total: 1500,
      paid: 2000,
      subtotal: 1500,
      items: [
        InvoiceItem(name: 'Cut', quantity: 1, unitPrice: 1500, total: 1500),
      ],
    );
    final doc = invoiceReceiptDoc(t, inv, change: 500);
    expect(doc.isAscii, isFalse);
    await tester.runAsync(() async {
      for (final paper in PaperSize.values) {
        final img = await renderReceipt(doc, paper);
        expect(img.width, paper.dots);
        expect(img.height, greaterThan(100));
        img.dispose();
      }
      final bytes = await ReceiptPrinter.bytesFor(doc, _printer);
      expect(_indexOf(bytes, [0x1D, 0x76, 0x30, 0x00]), greaterThan(0));
    });
  });
}
