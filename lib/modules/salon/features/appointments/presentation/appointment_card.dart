import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_detail_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_form_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_status_ui.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/open_receipt.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

/// Appointment card like the web mobile card (WEB_REFERENCE C9 / §3.1):
/// number, date + time, status, client, price, service, specialist and the
/// buttons Approve (when pending), Checkout, View, Edit.
class AppointmentCard extends ConsumerWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.tinted = false,
  });

  final Appointment appointment;

  /// Every other date group gets a light rose background (web list).
  final bool tinted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final a = appointment;
    final perms = ref.watch(permissionsProvider);
    final notifier = ref.read(appointmentsProvider.notifier);

    Future<void> view() async {
      if (await pushPage<bool>(
            context,
            AppointmentDetailPage(appointment: a),
          ) ==
          true) {
        notifier.refresh();
      }
    }

    Future<void> approve() async {
      try {
        await ref
            .read(appointmentsRepositoryProvider)
            .setStatus(a.id, AppointmentStatus.approved);
        if (context.mounted) AppSnack.success(context, t.commonSaved);
        notifier.refresh();
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> checkout() async {
      if (await pushPage<bool>(context, CheckoutPage(appointment: a)) == true) {
        notifier.refresh();
      }
    }

    Future<void> edit() async {
      if (await pushPage<bool>(context, AppointmentFormPage(appointment: a)) ==
          true) {
        notifier.refresh();
      }
    }

    final canEditPerm = perms.can(SalonPermissions.appointmentsEdit);
    final buttons = <Widget>[
      if (a.status == AppointmentStatus.open && canEditPerm)
        FilledButton(
          style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
          onPressed: approve,
          child: Text(t.apptApprove),
        ),
      if (a.canCheckout && perms.can(SalonPermissions.checkoutCreate))
        FilledButton.tonal(
          style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
          // Future bookings cannot be paid yet (web date.helper rule).
          onPressed: a.isFutureDate() ? null : checkout,
          child: Text(
            a.isFutureDate() ? t.apptScheduledOn(a.date) : t.apptCheckout,
          ),
        ),
      if (a.hasInvoice)
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
          onPressed: () => openInvoiceReceipt(context, ref, a.invoiceId!),
          icon: const Icon(Icons.print_outlined, size: 18),
          label: Text(t.apptPrint),
        ),
      OutlinedButton(
        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
        onPressed: view,
        child: Text(t.commonView),
      ),
      if (canEditPerm && a.canEdit)
        OutlinedButton(
          style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
          onPressed: edit,
          child: Text(t.commonEdit),
        ),
    ];

    final muted = AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted);
    return AppCard(
      onTap: view,
      color: tinted ? AppColors.petal.withValues(alpha: 0.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.number,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.rose,
                  ),
                ),
              ),
              StatusChip(
                label: appointmentStatusLabel(t, a.status),
                kind: appointmentStatusKind(a.status),
              ),
            ],
          ),
          Text('${a.date} ${formatApiTime(a.startTime)}'.trim(), style: muted),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  a.customerName.isEmpty ? a.customerPhone : a.customerName,
                  style: AppTextStyles.body,
                ),
              ),
              if (a.total > 0)
                Text(
                  Money.format(a.total),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          if (a.services.isNotEmpty)
            Text(a.services.map((s) => s.name).join(', '), style: muted),
          if (a.staffName.isNotEmpty) Text(a.staffName, style: muted),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: buttons,
          ),
        ],
      ),
    );
  }
}
