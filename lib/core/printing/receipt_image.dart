import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:pos/core/printing/esc_pos.dart';
import 'package:pos/core/printing/receipt_doc.dart';

/// Draws a [ReceiptDoc] as a black-on-white picture [paper] dots wide.
/// The phone's fonts draw Sinhala / Tamil, so every language prints right.
Future<ui.Image> renderReceipt(ReceiptDoc doc, PaperSize paper) async {
  final width = paper.dots.toDouble();
  const pad = 6.0;
  final inner = width - pad * 2;
  final size = paper == PaperSize.mm58 ? 22.0 : 26.0;

  TextPainter tp(
    String s, {
    bool bold = false,
    bool big = false,
    double? max,
    TextAlign align = TextAlign.left,
  }) => TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        color: const Color(0xFF000000),
        fontSize: big ? size * 1.5 : size,
        fontWeight: bold || big ? FontWeight.w700 : FontWeight.w400,
        height: 1.25,
      ),
    ),
    textAlign: align,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: max ?? inner);

  // Pass 1: lay out every block.
  final ops = <(double, void Function(Canvas, double))>[];
  final logo = doc.logo;
  if (logo != null) {
    final h = 96.0.clamp(0, logo.height.toDouble()).toDouble();
    final w = logo.width * h / logo.height;
    ops.add((
      h + pad,
      (c, y) => c.drawImageRect(
        logo,
        Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
        Rect.fromLTWH((width - w) / 2, y, w, h),
        Paint(),
      ),
    ));
  }
  for (final b in doc.blocks) {
    switch (b) {
      case RText():
        final align = switch (b.align) {
          PAlign.left => TextAlign.left,
          PAlign.center => TextAlign.center,
          PAlign.right => TextAlign.right,
        };
        final p = tp(b.text, bold: b.bold, big: b.big, align: align);
        ops.add((
          p.height,
          (c, y) {
            final dx = switch (b.align) {
              PAlign.left => pad,
              PAlign.center => (width - p.width) / 2,
              PAlign.right => width - pad - p.width,
            };
            p.paint(c, Offset(dx, y));
          },
        ));
      case RRow():
        final r = tp(b.right, bold: b.bold);
        final l = tp(b.left, bold: b.bold, max: inner - r.width - pad);
        ops.add((
          l.height > r.height ? l.height : r.height,
          (c, y) {
            l.paint(c, Offset(pad, y));
            r.paint(c, Offset(width - pad - r.width, y + l.height - r.height));
          },
        ));
      case RDivider():
        ops.add((
          size * 0.8,
          (c, y) => c.drawLine(
            Offset(pad, y + size * 0.4),
            Offset(width - pad, y + size * 0.4),
            Paint()
              ..color = const Color(0xFF000000)
              ..strokeWidth = 2,
          ),
        ));
      case RGap():
        ops.add((size * 0.6, (_, _) {}));
    }
  }

  // Pass 2: paint on white.
  final height = ops.fold<double>(pad * 2, (s, o) => s + o.$1).ceil();
  final rec = ui.PictureRecorder();
  final c = Canvas(rec)
    ..drawRect(
      Rect.fromLTWH(0, 0, width, height.toDouble()),
      Paint()..color = const Color(0xFFFFFFFF),
    );
  var y = pad;
  for (final (h, paint) in ops) {
    paint(c, y);
    y += h;
  }
  return rec.endRecording().toImage(paper.dots, height);
}

/// Image mode bytes: the picture + feed + cut.
Future<Uint8List> receiptAsImage(ReceiptDoc doc, PaperSize paper) async {
  final img = await renderReceipt(doc, paper);
  try {
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    final bits = monochrome(data!.buffer.asUint8List(), img.width, img.height);
    return (EscPos()
          ..init()
          ..raster(bits, (img.width + 7) ~/ 8)
          ..feed(3)
          ..cut())
        .bytes;
  } finally {
    img.dispose();
  }
}
