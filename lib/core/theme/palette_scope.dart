import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_theme.dart';

/// Sits under MaterialApp (its `builder`). It switches the [AppColors]
/// palette to the brightness of the active theme BEFORE the pages build, and
/// when the brightness changes it rebuilds every widget once (also `const`
/// ones), so no screen keeps light colours in dark mode. State is kept.
class PaletteScope extends StatefulWidget {
  const PaletteScope({super.key, required this.child});

  final Widget child;

  @override
  State<PaletteScope> createState() => _PaletteScopeState();
}

class _PaletteScopeState extends State<PaletteScope> {
  bool? _dark;

  void _rebuildAll() {
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    if (mounted) (context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    AppColors.useDark(dark);
    if (_dark != null && _dark != dark) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _rebuildAll());
    }
    _dark = dark;
    // Default status bar for pages without an AppBar (login, unlock ...).
    // Pages with the plum header override it through AppBarTheme.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.onPage(),
      child: widget.child,
    );
  }
}
