import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/platform/device_integrity.dart';
import 'package:pos/core/storage/secure_store.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Device setting key: the root warning was shown on this phone.
const rootWarningShownKey = 'root_warning_shown';

/// One-time "This phone is rooted" warning (owner decision 2026-12-09:
/// warn, never block). [check] is replaceable for tests.
Future<void> warnIfRooted(
  BuildContext context,
  WidgetRef ref, {
  Future<DeviceRisk> Function() check = DeviceIntegrity.check,
}) async {
  final store = ref.read(secureStoreProvider);
  if (await store.readValue(rootWarningShownKey) == '1') return;
  final risk = await check();
  if (!risk.shouldWarn || !context.mounted) return;
  await store.writeValue(rootWarningShownKey, '1');
  if (!context.mounted) return;
  final t = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.warning_amber_rounded),
      title: Text(t.rootWarningTitle),
      content: Text(t.rootWarningMessage),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(t.rootWarningOk),
        ),
      ],
    ),
  );
}
