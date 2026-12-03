import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// The app themes (light + dark). Built only from the tokens in this folder.
class AppTheme {
  const AppTheme._();

  /// Status bar on the plum header: light icons.
  static const SystemUiOverlayStyle onDarkHeader = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // Android
    statusBarBrightness: Brightness.dark, // iOS
    // Transparent (edge-to-edge) on every Android version: the page or the
    // plum bottom nav shows through. A solid colour here drew a light strip
    // under the bottom nav on Android 14 (15+ ignores it).
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  /// Status bar on a light page (login, unlock ...): dark icons in light
  /// mode, light icons in dark mode.
  static SystemUiOverlayStyle onPage() => SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: AppColors.isDark
        ? Brightness.light
        : Brightness.dark,
    statusBarBrightness: AppColors.isDark ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: AppColors.isDark
        ? Brightness.light
        : Brightness.dark,
  );

  static ThemeData light() => _build(dark: false);
  static ThemeData dark() => _build(dark: true);

  /// The palette is switched first, because every token reads it.
  static ThemeData _build({required bool dark}) {
    final before = AppColors.isDark;
    AppColors.useDark(dark);
    try {
      return _theme(dark);
    } finally {
      AppColors.useDark(before);
    }
  }

  static ThemeData _theme(bool dark) {
    final scheme = (dark ? const ColorScheme.dark() : const ColorScheme.light())
        .copyWith(
          primary: AppColors.rose,
          onPrimary: AppColors.onBrand,
          secondary: AppColors.plum,
          onSecondary: AppColors.onBrand,
          secondaryContainer: AppColors.petal,
          onSecondaryContainer: AppColors.onPetal,
          surface: AppColors.surface,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.inkMuted,
          surfaceContainerHighest: AppColors.petal,
          surfaceContainerHigh: AppColors.surface,
          surfaceContainer: AppColors.surface,
          surfaceContainerLow: AppColors.surface,
          outline: AppColors.border,
          outlineVariant: AppColors.border,
          error: AppColors.error,
          onError: AppColors.onBrand,
        );

    final textTheme = TextTheme(
      displaySmall: AppTextStyles.display,
      headlineSmall: AppTextStyles.title,
      titleLarge: AppTextStyles.title,
      titleMedium: AppTextStyles.section,
      titleSmall: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.bodySmall,
      bodySmall: AppTextStyles.label,
      labelLarge: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
      labelMedium: AppTextStyles.label,
      labelSmall: AppTextStyles.label,
    );

    OutlineInputBorder fieldBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: color),
    );

    final buttonText = AppTextStyles.body.copyWith(fontWeight: FontWeight.w600);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.paper,
      canvasColor: AppColors.surface,
      fontFamily: AppTextStyles.fontFamily,
      fontFamilyFallback: AppTextStyles.fontFallback,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: AppColors.ink),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.inkMuted,
        textColor: AppColors.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.plum,
        foregroundColor: AppColors.onBrand,
        systemOverlayStyle: onDarkHeader,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: AppTextStyles.title.copyWith(color: AppColors.onBrand),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.rose,
          foregroundColor: AppColors.onBrand,
          disabledBackgroundColor: AppColors.disabledBg,
          disabledForegroundColor: AppColors.disabledText,
          elevation: 0,
          // Never Size.fromHeight here: that is an INFINITE min width and
          // breaks buttons inside ListTile / Row / Wrap (POS went blank).
          minimumSize: const Size(64, AppSizes.primaryButtonHeight),
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.petal,
          foregroundColor: AppColors.onPetal,
          disabledBackgroundColor: AppColors.disabledBg,
          disabledForegroundColor: AppColors.disabledText,
          minimumSize: const Size(64, AppSizes.secondaryButtonHeight),
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.rose,
          side: BorderSide(color: AppColors.border),
          minimumSize: const Size(64, AppSizes.secondaryButtonHeight),
          shape: buttonShape,
        ),
      ),
      // Brand colours (Material's default would be lavender / purple).
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.rose,
        foregroundColor: AppColors.onBrand,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.rose,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.rose,
          minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
          textStyle: buttonText,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        labelStyle: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
        errorStyle: AppTextStyles.label.copyWith(color: AppColors.error),
        border: fieldBorder(AppColors.border),
        enabledBorder: fieldBorder(AppColors.border),
        focusedBorder: fieldBorder(AppColors.rose),
        errorBorder: fieldBorder(AppColors.error),
        focusedErrorBorder: fieldBorder(AppColors.error),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.petal,
        labelStyle: AppTextStyles.bodySmall,
        side: BorderSide(color: AppColors.border),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.petal,
          selectedForegroundColor: AppColors.onPetal,
          foregroundColor: AppColors.ink,
          side: BorderSide(color: AppColors.border),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.onBrand
              : AppColors.inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.rose
              : AppColors.disabledBg,
        ),
      ),
      // Small, single-line labels so Sinhala/Tamil names fit 5 tabs.
      navigationBarTheme: NavigationBarThemeData(
        labelPadding: EdgeInsets.zero,
        labelTextStyle: WidgetStatePropertyAll(
          AppTextStyles.label.copyWith(overflow: TextOverflow.ellipsis),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: AppColors.plum.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: AppTextStyles.section,
        contentTextStyle: AppTextStyles.body,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        showDragHandle: true,
        dragHandleColor: AppColors.border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        textStyle: AppTextStyles.body,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: AppTextStyles.body,
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(AppColors.surface),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.plum,
        contentTextStyle: AppTextStyles.bodySmall.copyWith(
          color: AppColors.onBrand,
        ),
        actionTextColor: AppColors.onBrand,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 6,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      dividerTheme: DividerThemeData(color: AppColors.border, space: 1),
    );
  }
}
