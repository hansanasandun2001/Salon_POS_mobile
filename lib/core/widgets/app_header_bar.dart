import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_text_styles.dart';

/// The one AppBar used on every main tab: big title, small muted subtitle
/// (business name, date ...) and optional actions on the right.
class AppHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const AppHeaderBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.compact = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  /// e.g. the menu button that opens the drawer.
  final Widget? leading;

  /// Smaller title (phones with many action icons).
  final bool compact;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 72,
      backgroundColor: AppColors.plum,
      foregroundColor: Colors.white,
      // Plum header: light status-bar icons (and AppBar keeps the content
      // below the status bar, so nothing overlaps).
      systemOverlayStyle: AppTheme.onDarkHeader,
      primary: true,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: leading,
      titleSpacing: leading == null ? null : 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shrink long titles (Tamil, font 1.3) instead of cutting them.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: (compact ? AppTextStyles.section : AppTextStyles.title)
                  .copyWith(color: Colors.white),
              maxLines: 1,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                subtitle!,
                maxLines: 1,
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
              ),
            ),
        ],
      ),
      actions: actions,
    );
  }
}
