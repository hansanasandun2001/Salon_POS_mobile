import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/idle_minutes.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/profile/biometric_tile.dart';

/// App-only "Security" settings, open to EVERY logged-in user:
/// biometric login on / off and the idle auto-lock time (device settings).
class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final minutes = ref.watch(idleMinutesProvider).value ?? defaultIdleMinutes;
    return Scaffold(
      appBar: AppHeaderBar(
        title: t.settingsSecurity,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          const BiometricTile(),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: minutes,
            decoration: InputDecoration(labelText: t.secIdleTitle),
            items: [
              for (final m in idleMinuteChoices)
                DropdownMenuItem(value: m, child: Text(t.secMinutes(m))),
            ],
            onChanged: (v) {
              if (v != null) ref.read(idleMinutesProvider.notifier).set(v);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            t.secIdleHint,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
