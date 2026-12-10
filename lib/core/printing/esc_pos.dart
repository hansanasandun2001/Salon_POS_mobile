import 'dart:typed_data';

import 'package:pos/core/printing/receipt_doc.dart';

/// Paper roll width.
enum PaperSize {
  mm58(dots: 384, columns: 32),
  mm80(dots: 576, columns: 48);

  const PaperSize({required this.dots, required this.columns});

  /// Printable width in dots (8 dots per mm, 203 dpi heads).
  final int dots;

  /// Characters per line in the printer's normal font.
  final int columns;
}

/// Tiny ESC/POS command builder (only what a receipt needs). Written here
/// instead of an old, unmaintained package (DECISIONS 2026-12-10).
class EscPos {
  final _b = BytesBuilder(copy: false);

  Uint8List get bytes => _b.toBytes();

  /// ESC @ : reset the printer.
  EscPos init() => _add([0x1B, 0x40]);

  /// ESC a n
  EscPos align(PAlign a) => _add([0x1B, 0x61, a.index]);

  /// ESC E n
  EscPos bold(bool on) => _add([0x1B, 0x45, on ? 1 : 0]);

  /// GS ! n : double width + height.
  EscPos big(bool on) => _add([0x1D, 0x21, on ? 0x11 : 0x00]);

  /// Plain text. Non-ASCII letters become '?' (the caller uses image mode
  /// for Sinhala / Tamil, see [ReceiptDoc.isAscii]).
  EscPos text(String s) => _add([
    for (final c in s.codeUnits)
      (c >= 0x20 && c <= 0x7E) || c == 0x0A ? c : 0x3F,
  ]);

  EscPos line([String s = '']) => text('$s\n');

  /// ESC d n : feed n lines.
  EscPos feed(int n) => _add([0x1B, 0x64, n]);

  /// GS V 66 0 : feed to the cutter and cut (printers without a cutter
  /// ignore it).
  EscPos cut() => _add([0x1D, 0x56, 0x42, 0x00]);

  /// GS v 0 : black/white picture. [bits] = rows of [widthBytes] bytes,
  /// first bit = left-most dot, 1 = black. Sent in bands so small printer
  /// buffers do not overflow.
  EscPos raster(Uint8List bits, int widthBytes, {int band = 128}) {
    final height = bits.length ~/ widthBytes;
    for (var y = 0; y < height; y += band) {
      final h = (height - y) < band ? height - y : band;
      _add([
        0x1D, 0x76, 0x30, 0x00, //
        widthBytes & 0xFF, widthBytes >> 8,
        h & 0xFF, h >> 8,
      ]);
      _b.add(bits.sublist(y * widthBytes, (y + h) * widthBytes));
    }
    return this;
  }

  EscPos _add(List<int> b) {
    _b.add(b);
    return this;
  }
}

/// Turns RGBA pixels into 1-bit rows for [EscPos.raster]. Dark pixels
/// (and not transparent) are black.
Uint8List monochrome(Uint8List rgba, int width, int height) {
  final wb = (width + 7) ~/ 8;
  final out = Uint8List(wb * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      final a = rgba[i + 3];
      final lum =
          (rgba[i] * 299 + rgba[i + 1] * 587 + rgba[i + 2] * 114) ~/ 1000;
      if (a > 127 && lum < 160) {
        out[y * wb + (x >> 3)] |= 0x80 >> (x & 7);
      }
    }
  }
  return out;
}

/// Text mode: the receipt in the printer's own font (English only).
Uint8List receiptAsText(ReceiptDoc doc, PaperSize paper) {
  final p = EscPos().init();
  final cols = paper.columns;
  for (final b in doc.blocks) {
    switch (b) {
      case RText():
        p
          ..align(b.align)
          ..bold(b.bold)
          ..big(b.big)
          ..line(b.text)
          ..big(false)
          ..bold(false);
      case RRow():
        p
          ..align(PAlign.left)
          ..bold(b.bold);
        for (final l in textRow(b.left, b.right, cols)) {
          p.line(l);
        }
        p.bold(false);
      case RDivider():
        p
          ..align(PAlign.left)
          ..line('-' * cols);
      case RGap():
        p.line();
    }
  }
  return (p
        ..feed(3)
        ..cut())
      .bytes;
}

/// "left ......... right" in [cols] characters; a long left part wraps and
/// the right part goes on the last line.
List<String> textRow(String left, String right, int cols) {
  final room = cols - right.length - 1;
  if (room < 4) return [left, right.padLeft(cols)];
  final lines = <String>[];
  var rest = left;
  while (rest.length > room) {
    var cut = rest.lastIndexOf(' ', room);
    if (cut <= 0) cut = room;
    lines.add(rest.substring(0, cut));
    rest = rest.substring(cut).trimLeft();
  }
  lines.add('${rest.padRight(room)} $right');
  return lines;
}
