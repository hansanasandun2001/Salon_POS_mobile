import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/account/data/api_account_deletion_repository.dart';
import 'package:pos/platform/account/domain/account_deletion_repository.dart';

/// Asks for the password, then deletes the account. Returns true only when
/// the server confirmed the deletion. Errors stay in the dialog (never a
/// fake success).
Future<bool> showDeleteAccountDialog(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountDialog(),
    ) ??
    false;

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() => _State();
}

class _State extends ConsumerState<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context);
    if (_password.text.isEmpty) {
      setState(() => _error = t.accountDeletePasswordRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountDeletionRepositoryProvider)
          .deleteMyAccount(password: _password.text);
      if (mounted) Navigator.of(context).pop(true);
    } on AccountDeletionUnavailable {
      if (mounted) setState(() => _error = t.accountDeleteUnavailable);
    } catch (e) {
      if (mounted) setState(() => _error = t.accountDeleteFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return AlertDialog(
      title: Text(t.accountDeleteTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.accountDeleteMessage, style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: t.loginPassword,
              controller: _password,
              obscureText: true,
              enabled: !_busy,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _busy ? null : _delete(),
              errorText: _error,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(t.cancel),
        ),
        TextButton(
          onPressed: _busy ? null : _delete,
          style: TextButton.styleFrom(foregroundColor: error),
          child: _busy
              ? SizedBox.square(
                  dimension: AppSizes.iconInRow,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: error,
                  ),
                )
              : Text(t.accountDeleteConfirm),
        ),
      ],
    );
  }
}
