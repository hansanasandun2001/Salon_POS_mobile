import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/app_lock.dart';
import 'package:pos/core/auth/biometric_service.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/l10n/app_localizations.dart';

/// After the first password login: "Enable biometric login?" (once).
/// Skipped on phones without fingerprint / face. The answer is remembered
/// until logout, so we never nag.
Future<void> offerBiometricLogin(BuildContext context, WidgetRef ref) async {
  if (ref.read(sessionProvider).value == null) return;
  final store = ref.read(secureStoreProvider);
  if (await store.readBiometricChoice() != null) return;
  // The shell may be gone after the wait (logout, session expired).
  if (!context.mounted) return;
  final bio = ref.read(biometricServiceProvider);
  if (!await bio.isAvailable()) return;
  if (!context.mounted) return;
  final t = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      // Tamil at font 1.3 on a small phone is taller than the screen.
      scrollable: true,
      icon: const Icon(Icons.fingerprint_rounded, size: 40),
      title: Text(t.bioOfferTitle),
      content: Text(t.bioOfferMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(t.bioNotNow),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(t.bioEnable),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  final lock = ref.read(appLockProvider.notifier);
  if (yes == true && await bio.authenticate(t.bioReasonEnable)) {
    await lock.setEnabled(true);
  } else {
    await lock.setEnabled(false);
  }
}
