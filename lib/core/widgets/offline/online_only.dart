import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Offline the app is read-only, except the POS sale and a new customer
/// (docs/OFFLINE_SYNC.md). Unknown network state counts as online.
bool isOfflineNow(WidgetRef ref) => ref.read(isOnlineProvider).value == false;

/// Call before a create / edit / delete that needs the server. Offline it
/// shows the reason and returns false.
bool requireOnline(BuildContext context, WidgetRef ref) {
  if (!isOfflineNow(ref)) return true;
  AppSnack.info(context, AppLocalizations.of(context).offlineCannotDo);
  return false;
}

/// "+ Add" button that looks disabled offline; a tap then explains why.
class OnlineOnlyFab extends ConsumerWidget {
  const OnlineOnlyFab({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.worksOffline = false,
    this.heroTag,
  });

  /// Like [FloatingActionButton.heroTag] (two FABs on one page).
  final Object? heroTag;

  final Widget label;
  final Widget icon;
  final VoidCallback onPressed;

  /// true for the few actions that also work offline (new customer).
  final bool worksOffline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(isOnlineProvider).value == false;
    final blocked = offline && !worksOffline;
    return FloatingActionButton.extended(
      heroTag: heroTag,
      backgroundColor: blocked ? AppColors.disabledBg : null,
      foregroundColor: blocked ? AppColors.disabledText : null,
      onPressed: blocked
          ? () => AppSnack.info(
              context,
              AppLocalizations.of(context).offlineCannotDo,
            )
          : onPressed,
      icon: icon,
      label: label,
    );
  }
}
