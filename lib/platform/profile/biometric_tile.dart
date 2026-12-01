import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/app_lock.dart';
import 'package:pos/core/auth/biometric_service.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';

/// (phone has biometrics, switch is on)
final _biometricStateProvider = FutureProvider.autoDispose<(bool, bool)>((
  ref,
) async {
  final available = await ref.watch(biometricServiceProvider).isAvailable();
  final enabled = await ref.read(appLockProvider.notifier).isEnabled();
  return (available, enabled);
});

/// On / off switch for fingerprint / face login (Profile page).
/// Hidden on phones without biometrics.
class BiometricTile extends ConsumerWidget {
  const BiometricTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final state = ref.watch(_biometricStateProvider).value;
    if (state == null) return const SizedBox.shrink();
    // No fingerprint / face enrolled: show the switch off and say why
    // (Settings > Security is for every user, B2).
    if (!state.$1) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(Icons.fingerprint_rounded),
        title: Text(t.bioSwitchTitle),
        subtitle: Text(t.bioNotSetUp),
        value: false,
        onChanged: null,
      );
    }

    Future<void> toggle(bool on) async {
      if (on) {
        // Prove it works (and that it is really the owner) before enabling.
        final ok = await ref
            .read(biometricServiceProvider)
            .authenticate(t.bioReasonEnable);
        if (!ok) {
          if (context.mounted) AppSnack.success(context, t.unlockFailed);
          return;
        }
      }
      await ref.read(appLockProvider.notifier).setEnabled(on);
      ref.invalidate(_biometricStateProvider);
    }

    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: const Icon(Icons.fingerprint_rounded),
      title: Text(t.bioSwitchTitle),
      subtitle: Text(t.bioSwitchSub),
      value: state.$2,
      onChanged: toggle,
    );
  }
}
