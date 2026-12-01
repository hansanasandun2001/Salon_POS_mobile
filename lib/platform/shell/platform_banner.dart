import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/l10n/app_localizations.dart';

/// One platform announcement (WEB_REFERENCE §3.12).
class PlatformAnnouncement {
  const PlatformAnnouncement({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
  });

  final String id;
  final String title;
  final String message;

  /// info | promo | warning | maintenance
  final String severity;
}

/// `GET /api/v1/super-admin/public/platform-config` (no login needed).
class PlatformConfig {
  const PlatformConfig({
    this.maintenance = false,
    this.maintenanceMessage = '',
    this.announcements = const [],
  });

  final bool maintenance;
  final String maintenanceMessage;
  final List<PlatformAnnouncement> announcements;

  factory PlatformConfig.fromJson(Map<String, dynamic> j) => PlatformConfig(
    maintenance: J.boolean(j, ['maintenance_mode']),
    maintenanceMessage: J.str(j, ['maintenance_message']),
    announcements: [
      for (final a in J.list(j, ['announcements']))
        if (J.boolean(a, ['is_active'], true))
          PlatformAnnouncement(
            id: J.str(a, ['id']),
            title: J.str(a, ['title']),
            message: J.str(a, ['message']),
            severity: J.str(a, ['severity'], 'info'),
          ),
    ],
  );
}

/// Loaded once per app run. A failure shows no banner (it is only a notice,
/// the app must work without it).
final platformConfigProvider = FutureProvider<PlatformConfig>((ref) async {
  try {
    final raw = await ref
        .read(apiClientProvider)
        .get<Map<String, dynamic>>(
          '/api/v1/super-admin/public/platform-config',
        );
    return PlatformConfig.fromJson(raw);
  } catch (_) {
    return const PlatformConfig();
  }
});

/// Announcement ids the user closed in this app run.
final dismissedAnnouncementsProvider =
    NotifierProvider<_Dismissed, Set<String>>(_Dismissed.new);

class _Dismissed extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  void add(String id) => state = {...state, id};
}

/// Maintenance bar + one dismissible bar per active announcement, shown at
/// the top of the shell.
class PlatformBanner extends ConsumerWidget {
  const PlatformBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(platformConfigProvider).value;
    if (cfg == null) return const SizedBox.shrink();
    final t = AppLocalizations.of(context);
    final dismissed = ref.watch(dismissedAnnouncementsProvider);
    final bars = <Widget>[
      if (cfg.maintenance)
        _Bar(
          text: cfg.maintenanceMessage.isEmpty
              ? t.platformMaintenance
              : cfg.maintenanceMessage,
          background: const Color(0xFFFFF1D6),
          foreground: const Color(0xFF9A5B00),
          icon: Icons.build_circle_outlined,
        ),
      for (final a in cfg.announcements)
        if (!dismissed.contains(a.id))
          _Bar(
            text: [a.title, a.message].where((e) => e.isNotEmpty).join(': '),
            background: switch (a.severity) {
              'warning' || 'maintenance' => const Color(0xFFFFF1D6),
              'promo' => const Color(0xFFFCE7F3),
              _ => const Color(0xFFE0ECFF),
            },
            foreground: switch (a.severity) {
              'warning' || 'maintenance' => const Color(0xFF9A5B00),
              'promo' => const Color(0xFF9D174D),
              _ => const Color(0xFF1D4ED8),
            },
            icon: Icons.campaign_outlined,
            onClose: () =>
                ref.read(dismissedAnnouncementsProvider.notifier).add(a.id),
          ),
    ];
    if (bars.isEmpty) return const SizedBox.shrink();
    return Column(mainAxisSize: MainAxisSize.min, children: bars);
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.text,
    required this.background,
    required this.foreground,
    required this.icon,
    this.onClose,
  });

  final String text;
  final Color background;
  final Color foreground;
  final IconData icon;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Material(
    color: background,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.bodySmall.copyWith(color: foreground),
              ),
            ),
            if (onClose != null)
              InkWell(
                onTap: onClose,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded, size: 18, color: foreground),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
