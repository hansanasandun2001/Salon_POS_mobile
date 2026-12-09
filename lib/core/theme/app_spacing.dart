/// Spacing, radius and size tokens (dp) from docs/DESIGN.md §1.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Screen side padding.
  static const double screenPadding = 16;

  /// Gap between list cards / between sections.
  static const double listGap = 8;
  static const double sectionGap = 24;
}

class AppRadius {
  const AppRadius._();

  static const double field = 12;
  static const double card = 12;
  static const double button = 14;
  static const double hero = 16;
  static const double pill = 999;
}

class AppSizes {
  const AppSizes._();

  static const double touchTarget = 48;
  static const double primaryButtonHeight = 52;
  static const double secondaryButtonHeight = 48;
  static const double fieldHeight = 56;
  static const double listRowMinHeight = 64;
  static const double bottomNavHeight = 64;
  static const double icon = 24;
  static const double iconInRow = 20;
  static const double iconTiny = 14;

  /// Bottom padding of a list under a floating "Add" button: FAB height 56
  /// + FAB margin 16 + 16 gap, so the last item scrolls fully above it.
  static const double fabClearance = 56 + 16 + 16;
}
