import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/shell/profile_avatar.dart';
import 'package:pos/platform/shell/role_label.dart';
import 'package:pos/platform/shell/shell_scaffold_key.dart';
import 'package:pos/platform/sync/sync_status_button.dart';

/// Header of every main page, like the web header adapted for phones:
/// menu button, title, search, notification bell, POS Terminal button and
/// the profile avatar (name + role show next to it on wide screens).
class ShellHeaderBar extends ConsumerWidget implements PreferredSizeWidget {
  const ShellHeaderBar({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final module = ref.watch(activeModuleProvider);
    final perms = ref.watch(permissionsProvider);
    final unread = ref.watch(module.unreadBadge);
    final width = MediaQuery.sizeOf(context).width;
    final posPath = module.posTerminalPath;
    final showPos = posPath != null && perms.can(module.posTerminalPermission);

    return AppHeaderBar(
      title: title,
      subtitle: subtitle,
      compact: width < 400,
      leading: IconButton(
        tooltip: t.navMenu,
        icon: const Icon(Icons.menu_rounded),
        onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
      ),
      actions: [
        // Offline bills waiting / with a problem (hidden when none).
        const SyncStatusButton(),
        if (module.globalSearch case final search?)
          IconButton(
            tooltip: t.searchTitle,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => pushPage<void>(context, search()),
          ),
        if (module.notificationsPath != null)
          IconButton(
            tooltip: t.navNotifications,
            visualDensity: VisualDensity.compact,
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text(unread > 99 ? '99+' : '$unread'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
            onPressed: () => context.go(module.notificationsPath!),
          ),
        if (showPos)
          width >= 420
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: FilledButton.icon(
                    onPressed: () => context.go(posPath),
                    icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                    label: Text(t.navPosTerminal),
                  ),
                )
              : IconButton(
                  tooltip: t.navPosTerminal,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.rose,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.point_of_sale_rounded),
                  onPressed: () => context.go(posPath),
                ),
        if (session != null)
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: () => context.go(AppPaths.profile),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Semantics(
                    label: t.navProfile,
                    child: ProfileAvatar(name: displayName(session)),
                  ),
                  if (width >= 600) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName(session), style: AppTextStyles.label),
                        Text(
                          roleLabel(session),
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
