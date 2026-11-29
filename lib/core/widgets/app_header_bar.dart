import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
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
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      // Soft raised bar: subtle gradient, rounded bottom, plum-tinted shadow.
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.gradientHeader,
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
          boxShadow: AppShadows.raised,
        ),
      ),
      leading: leading,
      titleSpacing: leading == null ? null : 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: compact ? AppTextStyles.section : AppTextStyles.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null && subtitle!.isNotEmpty)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
        ],
      ),
      actions: actions,
    );
  }
}
