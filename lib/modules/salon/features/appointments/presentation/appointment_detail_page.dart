import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_form_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_status_ui.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/open_receipt.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

/// One appointment: details + the actions allowed for its status and for the
/// user's permissions. Pops `true` when something changed.
class AppointmentDetailPage extends ConsumerStatefulWidget {
  const AppointmentDetailPage({super.key, required this.appointment});

  final Appointment appointment;

  @override
  ConsumerState<AppointmentDetailPage> createState() =>
      _AppointmentDetailPageState();
}

class _AppointmentDetailPageState extends ConsumerState<AppointmentDetailPage> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      AppSnack.success(context, AppLocalizations.of(context).commonSaved);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      AppSnack.error(context, e);
    }
  }

  Future<void> _cancel() async {
    final t = AppLocalizations.of(context);
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.apptCancelConfirm),
        content: TextField(
          controller: reason,
          decoration: InputDecoration(labelText: t.apptCancelReason),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.apptKeep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.apptCancel),
          ),
        ],
      ),
    );
    final text = reason.text.trim();
    reason.dispose();
    if (ok != true) return;
    final repo = ref.read(appointmentsRepositoryProvider);
    await _run(
      () => repo.cancel(widget.appointment.id, text.isEmpty ? null : text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final a = widget.appointment;
    final perms = ref.watch(permissionsProvider);
    final repo = ref.read(appointmentsRepositoryProvider);
    final canEditPerm = perms.can(SalonPermissions.appointmentsEdit);
    final canCheckoutPerm = perms.can(SalonPermissions.checkoutCreate);

    final actions = <Widget>[];
    void add(Widget w) {
      actions
        ..add(w)
        ..add(const SizedBox(height: AppSpacing.sm));
    }

    if (canEditPerm) {
      if (a.status == AppointmentStatus.open) {
        add(
          AppButton(
            label: t.apptApprove,
            isLoading: _busy,
            onPressed: () =>
                _run(() => repo.setStatus(a.id, AppointmentStatus.approved)),
          ),
        );
      }
      if (a.status == AppointmentStatus.approved) {
        add(
          AppButton(
            label: t.apptStart,
            isLoading: _busy,
            onPressed: () =>
                _run(() => repo.setStatus(a.id, AppointmentStatus.inProgress)),
          ),
        );
      }
    }
    if (a.canCheckout && canCheckoutPerm) {
      add(
        AppButton(
          label: a.isFutureDate() ? t.apptScheduledOn(a.date) : t.apptCheckout,
          onPressed: _busy || a.isFutureDate()
              ? null
              : () async {
                  final done = await pushPage<bool>(
                    context,
                    CheckoutPage(appointment: a),
                  );
                  if (done == true && mounted) {
                    Navigator.of(this.context).pop(true);
                  }
                },
        ),
      );
    }
    if (a.hasInvoice) {
      add(
        AppButton(
          label: t.apptPrint,
          variant: AppButtonVariant.secondary,
          onPressed: _busy
              ? null
              : () => openInvoiceReceipt(context, ref, a.invoiceId!),
        ),
      );
    }
    if (a.status == AppointmentStatus.inProgress && canEditPerm) {
      if (a.hasInvoice) {
        add(
          AppButton(
            label: t.apptComplete,
            isLoading: _busy,
            onPressed: () =>
                _run(() => repo.setStatus(a.id, AppointmentStatus.done)),
          ),
        );
      } else {
        add(
          Text(
            t.apptNeedsPayment,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
          ),
        );
      }
    }
    if (canEditPerm && a.canEdit) {
      add(
        AppButton(
          label: t.commonEdit,
          variant: AppButtonVariant.secondary,
          onPressed: _busy
              ? null
              : () async {
                  final saved = await pushPage<bool>(
                    context,
                    AppointmentFormPage(appointment: a),
                  );
                  if (saved == true && mounted) {
                    Navigator.of(this.context).pop(true);
                  }
                },
        ),
      );
    }
    if (canEditPerm &&
        a.status != AppointmentStatus.done &&
        a.status != AppointmentStatus.cancelled) {
      add(
        AppButton(
          label: t.apptCancel,
          variant: AppButtonVariant.text,
          onPressed: _busy ? null : _cancel,
        ),
      );
    }

    return Scaffold(
      appBar: AppHeaderBar(
        title: a.number.isEmpty ? t.navAppointments : a.number,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: StatusChip(
              label: appointmentStatusLabel(t, a.status),
              kind: appointmentStatusKind(a.status),
            ),
          ),
          DisplayRow(label: t.commonName, value: a.customerName),
          if (a.customerPhone.isNotEmpty)
            DisplayRow(label: t.commonPhone, value: a.customerPhone),
          DisplayRow(
            label: t.commonDate,
            value: '${a.date}  ${formatApiTime(a.startTime)}',
          ),
          if (a.staffName.isNotEmpty)
            DisplayRow(label: t.apptStaff, value: a.staffName),
          if (a.durationMinutes > 0)
            DisplayRow(
              label: t.apptDuration,
              value: t.serviceMinutes('${a.durationMinutes}'),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(t.apptServices, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.sm),
          for (final s in a.services)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.quantity > 1 ? '${s.name} × ${s.quantity}' : s.name,
                      style: AppTextStyles.body,
                    ),
                  ),
                  Text(Money.format(s.unitPrice * s.quantity)),
                ],
              ),
            ),
          const Divider(),
          Row(
            children: [
              Expanded(child: Text(t.apptTotal, style: AppTextStyles.section)),
              Text(Money.format(a.total), style: AppTextStyles.section),
            ],
          ),
          if (a.notes.isNotEmpty)
            DisplayRow(label: t.commonNotes, value: a.notes),
          const SizedBox(height: AppSpacing.xl),
          ...actions,
        ],
      ),
    );
  }
}
