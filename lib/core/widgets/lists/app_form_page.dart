import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Page for a create / edit form: title, scrollable fields, Save at the bottom
/// (above the keyboard). [onSave] null or [saving] true disables the button.
class AppFormPage extends ConsumerWidget {
  const AppFormPage({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.saving = false,
    this.saveLabel,
    this.worksOffline = false,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onSave;
  final bool saving;
  final String? saveLabel;

  /// Offline the app is read-only: Save explains why, unless this form also
  /// works offline (new customer).
  final bool worksOffline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final blocked = !worksOffline && ref.watch(isOnlineProvider).value == false;
    return Scaffold(
      appBar: AppHeaderBar(
        title: title,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  if (blocked) ...[
                    InfoBanner(
                      message: t.offlineCannotDo,
                      kind: BannerKind.warning,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  for (final c in children) ...[
                    c,
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppButton(
                label: saveLabel ?? t.save,
                isLoading: saving,
                onPressed: saving
                    ? null
                    : blocked
                    ? () => AppSnack.info(context, t.offlineCannotDo)
                    : onSave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
