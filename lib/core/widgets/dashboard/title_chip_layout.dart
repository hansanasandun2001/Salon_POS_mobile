// Render object: public constructor names, private fields with setters.
// ignore_for_file: prefer_initializing_formals
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays out a [heading] and a [chip]:
/// - one row (chip on the right) when [title] fits next to the chip in at
///   most 2 lines and no single word is wider than that space;
/// - otherwise the chip goes under the heading.
/// The decision uses the real chip width, so it is the same rule in every
/// language and text scale, and the two never overlap.
class TitleChipLayout extends MultiChildRenderObjectWidget {
  TitleChipLayout({
    super.key,
    required this.title,
    required this.titleStyle,
    required Widget heading,
    required Widget chip,
    this.gap = 8,
  }) : super(children: [heading, chip]);

  final String title;
  final TextStyle titleStyle;
  final double gap;

  @override
  RenderTitleChip createRenderObject(BuildContext context) => RenderTitleChip(
    title: title,
    style: titleStyle,
    gap: gap,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderTitleChip renderObject) {
    renderObject
      ..title = title
      ..style = titleStyle
      ..gap = gap
      ..textDirection = Directionality.of(context)
      ..textScaler = MediaQuery.textScalerOf(context);
  }
}

/// True when [title] fits in [width] in at most [maxLines] lines without
/// breaking any word. Pure; used by the layout and by tests.
bool titleFits({
  required String title,
  required TextStyle style,
  required double width,
  required TextDirection textDirection,
  TextScaler textScaler = TextScaler.noScaling,
  int maxLines = 2,
}) {
  if (width <= 0) return false;
  TextPainter painter(String text, int lines) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: lines,
  );
  final whole = painter(title, maxLines)..layout(maxWidth: width);
  final tooLong = whole.didExceedMaxLines;
  whole.dispose();
  if (tooLong) return false;
  for (final word in title.split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    final p = painter(word, 1)..layout();
    final w = p.width;
    p.dispose();
    if (w > width) return false;
  }
  return true;
}

class _SlotData extends ContainerBoxParentData<RenderBox> {}

/// Render object of [TitleChipLayout] (child 0 = heading, child 1 = chip).
class RenderTitleChip extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotData> {
  RenderTitleChip({
    required String title,
    required TextStyle style,
    required double gap,
    required TextDirection textDirection,
    required TextScaler textScaler,
  }) : _title = title,
       _style = style,
       _gap = gap,
       _dir = textDirection,
       _scaler = textScaler;

  String _title;
  TextStyle _style;
  double _gap;
  TextDirection _dir;
  TextScaler _scaler;

  set title(String v) {
    if (_title == v) return;
    _title = v;
    markNeedsLayout();
  }

  set style(TextStyle v) {
    if (_style == v) return;
    _style = v;
    markNeedsLayout();
  }

  set gap(double v) {
    if (_gap == v) return;
    _gap = v;
    markNeedsLayout();
  }

  set textDirection(TextDirection v) {
    if (_dir == v) return;
    _dir = v;
    markNeedsLayout();
  }

  set textScaler(TextScaler v) {
    if (_scaler == v) return;
    _scaler = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotData) child.parentData = _SlotData();
  }

  @override
  void performLayout() {
    final heading = firstChild!;
    final chip = childAfter(heading)!;
    final maxW = constraints.maxWidth;
    final rtl = _dir == TextDirection.rtl;
    chip.layout(BoxConstraints(maxWidth: maxW), parentUsesSize: true);
    final side = maxW - chip.size.width - _gap;
    final row = titleFits(
      title: _title,
      style: _style,
      width: side,
      textDirection: _dir,
      textScaler: _scaler,
    );
    final hp = heading.parentData! as _SlotData;
    final cp = chip.parentData! as _SlotData;
    if (row) {
      heading.layout(BoxConstraints(maxWidth: side), parentUsesSize: true);
      hp.offset = Offset(rtl ? maxW - heading.size.width : 0, 0);
      cp.offset = Offset(rtl ? 0 : maxW - chip.size.width, 0);
      size = constraints.constrain(
        Size(maxW, math.max(heading.size.height, chip.size.height)),
      );
    } else {
      heading.layout(BoxConstraints(maxWidth: maxW), parentUsesSize: true);
      hp.offset = Offset(rtl ? maxW - heading.size.width : 0, 0);
      final y = heading.size.height + _gap;
      cp.offset = Offset(rtl ? maxW - chip.size.width : 0, y);
      size = constraints.constrain(Size(maxW, y + chip.size.height));
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
