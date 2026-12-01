import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/core/widgets/offline_banner.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Wraps the whole app: shows the OfflineBanner on top of every screen
/// while the phone is offline. Use in `MaterialApp.builder`.
///
/// The banner sits below the status bar, so the page under it gets NO top
/// padding (otherwise its header was pushed down a second time: a big empty
/// strip, found 2026-12-01).
class OfflineBannerHost extends ConsumerWidget {
  const OfflineBannerHost({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider).value ?? true;
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final l10n = AppLocalizations.of(context);
    // Same widget tree online and offline, so pages keep their state.
    return Column(
      children: [
        if (!online)
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppTheme.onPage(),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                bottom: false,
                child: OfflineBanner(
                  message: l10n.offlineMessage,
                  pendingText: pending > 0 ? l10n.pendingBills(pending) : null,
                ),
              ),
            ),
          ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: !online,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
