import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';

/// Top card of the POS: "Walk-in Customer" + "Load Appointment" (web), or
/// the loaded appointment with an "include its services" switch.
class PosModeCard extends StatelessWidget {
  const PosModeCard({
    super.key,
    required this.appointment,
    required this.includeServices,
    required this.enabled,
    required this.onLoad,
    required this.onClear,
    required this.onIncludeChanged,
  });

  final Appointment? appointment;
  final bool includeServices;
  final bool enabled;

  /// `null` = the appointment is fixed (opened from the appointment card).
  final VoidCallback? onLoad;
  final VoidCallback? onClear;
  final ValueChanged<bool> onIncludeChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final a = appointment;
    if (a == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.petal,
                  foregroundColor: AppColors.onPetal,
                  child: const Icon(Icons.person_outline_rounded),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.coWalkInTitle, style: AppTextStyles.body),
                      Text(
                        t.coWalkInBody,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (onLoad != null) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: enabled ? onLoad : null,
                icon: const Icon(Icons.event_available_outlined, size: 18),
                label: Text(t.coLoadAppointment),
              ),
            ],
          ],
        ),
      );
    }
    final services = a.services.map((s) => s.name).join(', ');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.event_available_rounded, color: AppColors.rose),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  [
                    a.number,
                    a.customerName,
                  ].where((e) => e.isNotEmpty).join(' · '),
                  style: AppTextStyles.body,
                ),
              ),
              if (onClear != null)
                IconButton(
                  tooltip: t.coClearAppt,
                  onPressed: enabled ? onClear : null,
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          Text(
            [
              a.date,
              a.startTime,
              services,
            ].where((e) => e.isNotEmpty).join(' · '),
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${t.coIncludeAppt} (${Money.format(a.total)})',
              style: AppTextStyles.bodySmall,
            ),
            value: includeServices,
            onChanged: enabled ? onIncludeChanged : null,
          ),
        ],
      ),
    );
  }
}
