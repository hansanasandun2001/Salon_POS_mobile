import 'dart:ui' as ui;

/// Text alignment on paper.
enum PAlign { left, center, right }

/// One block of a printed receipt. Modules build a [ReceiptDoc] from their
/// own data (bill, refund ...); core prints it as text or as an image.
sealed class ReceiptBlock {
  const ReceiptBlock();
}

/// A line (or a long text that wraps).
class RText extends ReceiptBlock {
  const RText(
    this.text, {
    this.align = PAlign.left,
    this.bold = false,
    this.big = false,
  });
  final String text;
  final PAlign align;
  final bool bold;

  /// Double size (shop name, "REFUND").
  final bool big;
}

/// Left text + right text (item and price, label and amount).
class RRow extends ReceiptBlock {
  const RRow(this.left, this.right, {this.bold = false});
  final String left;
  final String right;
  final bool bold;
}

class RDivider extends ReceiptBlock {
  const RDivider();
}

class RGap extends ReceiptBlock {
  const RGap();
}

/// A whole receipt. [logo] is printed only in image mode.
class ReceiptDoc {
  const ReceiptDoc(this.blocks, {this.logo});
  final List<ReceiptBlock> blocks;
  final ui.Image? logo;

  /// All text is plain English letters / digits: the printer's own font
  /// can print it (fast text mode). Sinhala / Tamil need image mode.
  bool get isAscii {
    final ascii = RegExp(r'^[\x20-\x7E\n]*$');
    for (final b in blocks) {
      final ok = switch (b) {
        RText(:final text) => ascii.hasMatch(text),
        RRow(:final left, :final right) =>
          ascii.hasMatch(left) && ascii.hasMatch(right),
        _ => true,
      };
      if (!ok) return false;
    }
    return true;
  }
}
