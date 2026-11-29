import 'package:flutter/material.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Asks "are you sure?" before a risky action. Returns true when confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  String? title,
  String? message,
  String? confirmLabel,
  bool danger = true,
}) async {
  final t = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title ?? t.confirmDeleteTitle),
      content: Text(message ?? t.confirmDeleteMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(t.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: danger
              ? TextButton.styleFrom(
                  foregroundColor: Theme.of(ctx).colorScheme.error,
                )
              : null,
          child: Text(confirmLabel ?? t.commonDelete),
        ),
      ],
    ),
  );
  return result ?? false;
}
