import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/staff_policies.dart';

/// Login & Shift Policies. Stored on this phone only; nothing enforces them
/// (same as the web, which keeps them in the browser).
class StaffPoliciesTab extends ConsumerStatefulWidget {
  const StaffPoliciesTab({super.key});

  @override
  ConsumerState<StaffPoliciesTab> createState() => _State();
}

class _State extends ConsumerState<StaffPoliciesTab> {
  StaffPolicies? _p;

  Widget _switch(String label, bool v, ValueChanged<bool> on) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    value: v,
    onChanged: on,
  );

  Widget _minutes(String label, int v, ValueChanged<int> on) => Row(
    children: [
      Expanded(child: Text(label)),
      IconButton(
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: v > 5 ? () => on(v - 5) : null,
      ),
      Text('$v', style: AppTextStyles.body),
      IconButton(
        icon: const Icon(Icons.add_circle_outline),
        onPressed: v < 240 ? () => on(v + 5) : null,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final loaded = ref.watch(staffPoliciesProvider);
    if (!loaded.hasValue) return const LoadingView();
    final p = _p ??= loaded.requireValue;
    void set(StaffPolicies n) => setState(() => _p = n);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        InfoBanner(message: t.ssPoliciesLocalNote, kind: BannerKind.warning),
        const SizedBox(height: AppSpacing.sm),
        _switch(
          t.polRequirePin,
          p.requirePin,
          (v) => set(p.copyWith(requirePin: v)),
        ),
        _minutes(
          t.polAutoLogout,
          p.autoLogoutMinutes,
          (v) => set(p.copyWith(autoLogoutMinutes: v)),
        ),
        _switch(
          t.polWorkingHours,
          p.restrictToWorkingHours,
          (v) => set(p.copyWith(restrictToWorkingHours: v)),
        ),
        _switch(
          t.polOwnBookings,
          p.ownBookingsOnly,
          (v) => set(p.copyWith(ownBookingsOnly: v)),
        ),
        _switch(
          t.polAutoAssign,
          p.autoAssignWalkIns,
          (v) => set(p.copyWith(autoAssignWalkIns: v)),
        ),
        _switch(
          t.polEnforceBreaks,
          p.enforceBreaks,
          (v) => set(p.copyWith(enforceBreaks: v)),
        ),
        _minutes(
          t.polBreakMinutes,
          p.breakMinutes,
          (v) => set(p.copyWith(breakMinutes: v)),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          t.ssPoliciesHint,
          style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: t.polSave,
          onPressed: () async {
            await ref.read(staffPoliciesProvider.notifier).save(p);
            if (context.mounted) AppSnack.success(context, t.commonSaved);
          },
        ),
      ],
    );
  }
}
