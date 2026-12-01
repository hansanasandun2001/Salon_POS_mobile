import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/modules/salon/features/checkout/presentation/catalog_inline.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/receipt_page.dart';
import 'package:pos/modules/salon/features/ledger/presentation/ledger_screens.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(ref.watch(apiClientProvider)),
);

/// POS Terminal. As a tab ([embedded]) it is a walk-in sale; pushed from an
/// appointment it checks that booking out. Online only for now.
class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key, this.appointment, this.embedded = false});

  final Appointment? appointment;
  final bool embedded;

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _discount = TextEditingController();
  final _paid = TextEditingController();
  List<CartLine> _lines = [];
  bool _includeAppointment = true;
  String _method = 'cash';
  bool _submitting = false;
  Appointment? _picked;
  bool _apptMode = false;

  Appointment? get _appt => widget.appointment ?? _picked;

  @override
  void initState() {
    super.initState();
    final a = _appt;
    if (a != null) {
      _name.text = a.customerName;
      _phone.text = a.customerPhone;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _discount.dispose();
    _paid.dispose();
    super.dispose();
  }

  num _parse(TextEditingController c) =>
      num.tryParse(c.text.replaceAll(',', '').trim()) ?? 0;

  num get _apptSubtotal =>
      (_appt != null && _includeAppointment) ? _appt!.total : 0;

  CartTotals get _totals => CartTotals(
    subtotal: _apptSubtotal + _lines.fold<num>(0, (a, l) => a + l.total),
    discount: _parse(_discount),
    paid: _parse(_paid),
  );

  void _addLine(CartLine line) {
    final i = _lines.indexWhere(
      (l) => l.id == line.id && l.isProduct == line.isProduct,
    );
    setState(() {
      if (i < 0) {
        _lines = [..._lines, line];
      } else {
        _setQty(i, _lines[i].quantity + 1);
      }
    });
  }

  void _setQty(int i, int q) {
    final l = _lines[i];
    if (q <= 0) {
      _lines = [..._lines]..removeAt(i);
      return;
    }
    final max = l.maxQuantity;
    if (max != null && q > max) {
      AppSnack.success(
        context,
        AppLocalizations.of(context).coOnlyUnits('$max'),
      );
      return;
    }
    _lines = [..._lines]..[i] = l.withQuantity(q);
  }

  Future<void> _pickAppointment() async {
    final a = await showModalBottomSheet<Appointment>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _OpenAppointmentsSheet(),
    );
    if (a == null || !mounted) return;
    setState(() {
      _picked = a;
      _includeAppointment = true;
      _name.text = a.customerName;
      _phone.text = a.customerPhone;
    });
  }

  void _clearAppointment() => setState(() {
    _picked = null;
    _name.clear();
    _phone.clear();
  });

  Future<void> _submit() async {
    final totals = _totals;
    if (!totals.canComplete) return;
    setState(() => _submitting = true);
    try {
      final invoice = await ref
          .read(checkoutRepositoryProvider)
          .submit(
            appointmentId: _appt?.id,
            customerName: _name.text.trim(),
            customerPhone: _phone.text.trim(),
            includeAppointmentServices: _appt != null && _includeAppointment,
            services: _lines.where((l) => !l.isProduct).toList(),
            products: _lines.where((l) => l.isProduct).toList(),
            discount: totals.discount,
            method: _method,
            paid: totals.paid,
          );
      if (!mounted) return;
      final change = totals.change;
      await pushPage<void>(
        context,
        ReceiptPage(invoice: invoice, change: change),
      );
      if (!mounted) return;
      if (widget.appointment != null) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _picked = null;
          _apptMode = false;
          _lines = [];
          _submitting = false;
          _discount.clear();
          _paid.clear();
          _name.clear();
          _phone.clear();
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      AppSnack.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final canDiscount = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.discountsApply);
    final totals = _totals;
    final a = _appt;
    final appBar = widget.embedded
        ? ShellHeaderBar(title: t.navCheckout) as PreferredSizeWidget
        : AppHeaderBar(
            title: t.apptCheckout,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          );

    return Scaffold(
      appBar: appBar,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          if (!(ref.watch(isOnlineProvider).value ?? true)) ...[
            InfoBanner(message: t.coOnlineOnly, kind: BannerKind.warning),
            const SizedBox(height: AppSpacing.md),
          ],
          if (widget.embedded && widget.appointment == null) ...[
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(t.coWalkIn)),
                ButtonSegment(value: true, label: Text(t.coFromAppointment)),
              ],
              selected: {_apptMode},
              onSelectionChanged: _submitting
                  ? null
                  : (s) {
                      setState(() => _apptMode = s.first);
                      if (!_apptMode) _clearAppointment();
                    },
            ),
            if (_apptMode)
              _picked == null
                  ? OutlinedButton.icon(
                      onPressed: _submitting ? null : _pickAppointment,
                      icon: const Icon(Icons.event_available_outlined),
                      label: Text(t.coPickAppt),
                    )
                  : ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_available_outlined),
                      title: Text(_picked!.number),
                      subtitle: Text(_picked!.customerName),
                      trailing: IconButton(
                        tooltip: t.coClearAppt,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _submitting ? null : _clearAppointment,
                      ),
                    ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: t.coCustomerOptional,
            controller: _name,
            enabled: a == null && !_submitting,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: '${t.commonPhone} (${t.commonOptional})',
            controller: _phone,
            keyboardType: TextInputType.phone,
            enabled: a == null && !_submitting,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(t.coItems, style: AppTextStyles.section),
          if (a != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${t.coIncludeAppt} (${Money.format(a.total)})'),
              value: _includeAppointment,
              onChanged: _submitting
                  ? null
                  : (v) => setState(() => _includeAppointment = v),
            ),
          for (var i = 0; i < _lines.length; i++) _lineRow(i),
          const SizedBox(height: AppSpacing.sm),
          const SizedBox(height: AppSpacing.md),
          CatalogInline(enabled: !_submitting, onAdd: _addLine),
          const SizedBox(height: AppSpacing.xl),
          if (canDiscount) ...[
            AppTextField(
              label: t.coDiscount,
              controller: _discount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              enabled: !_submitting,
              errorText: totals.discountOk ? null : t.coDiscountTooBig,
              onChanged: (_) => setState(() {}),
            ),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final pct in const [5, 10, 15])
                  ActionChip(
                    label: Text('$pct%'),
                    onPressed: _submitting || totals.subtotal <= 0
                        ? null
                        : () => setState(
                            () => _discount.text =
                                '${(totals.subtotal * pct / 100).round()}',
                          ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(t.coPayment, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _method,
            items: [
              for (final m in checkoutMethods)
                DropdownMenuItem(value: m, child: Text(paymentLabel(t, m))),
            ],
            onChanged: _submitting
                ? null
                : (v) => setState(() => _method = v ?? _method),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: t.coPaidAmount,
            controller: _paid,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            enabled: !_submitting,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final m in const ['cash', 'card'])
                ActionChip(
                  label: Text(m == 'cash' ? t.coCashFull : t.coCardFull),
                  onPressed: _submitting || totals.grandTotal <= 0
                      ? null
                      : () => setState(() {
                          _method = m;
                          _paid.text = '${totals.grandTotal}';
                        }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _total(t.coSubtotal, totals.subtotal),
          if (totals.discount > 0)
            _total(t.coDiscount.replaceAll(' (Rs.)', ''), -totals.discount),
          _total(t.coGrandTotal, totals.grandTotal, bold: true),
          if (totals.balanceDue > 0 && totals.subtotal > 0)
            _total(t.coBalance, totals.balanceDue, color: AppColors.error),
          if (totals.change > 0) _total(t.coChange, totals.change),
          const SizedBox(height: AppSpacing.lg),
          if (totals.subtotal <= 0)
            Text(
              t.coEmptyCart,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            )
          else if (totals.balanceDue > 0)
            Text(
              t.coFullRequired,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: t.coComplete,
            isLoading: _submitting,
            onPressed: totals.canComplete && !_submitting ? _submit : null,
          ),
        ],
      ),
    );
  }

  Widget _lineRow(int i) {
    final l = _lines[i];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.name, style: AppTextStyles.body),
                Text(
                  Money.format(l.unitPrice),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: _submitting
                ? null
                : () => setState(() => _setQty(i, l.quantity - 1)),
          ),
          Text('${l.quantity}', style: AppTextStyles.body),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _submitting
                ? null
                : () => setState(() => _setQty(i, l.quantity + 1)),
          ),
          SizedBox(
            width: 92,
            child: Text(Money.format(l.total), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _total(String label, num value, {bool bold = false, Color? color}) {
    final style = (bold ? AppTextStyles.section : AppTextStyles.body).copyWith(
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            value < 0 ? '-${Money.format(-value)}' : Money.format(value),
            style: style,
          ),
        ],
      ),
    );
  }
}

/// Bookings that can still be paid (Approved / In Progress, no invoice).
final _openAppointmentsProvider = FutureProvider.autoDispose<List<Appointment>>(
  (ref) async {
    final repo = ref.watch(appointmentsRepositoryProvider);
    final pages = await Future.wait([
      repo.list(page: 1, pageSize: 50, status: AppointmentStatus.approved),
      repo.list(page: 1, pageSize: 50, status: AppointmentStatus.inProgress),
    ]);
    return [
      for (final p in pages)
        for (final a in p.items)
          if (a.canCheckout) a,
    ];
  },
);

class _OpenAppointmentsSheet extends ConsumerWidget {
  const _OpenAppointmentsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(_openAppointmentsProvider);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Text(t.coPickApptTitle, style: AppTextStyles.section),
          ),
          Expanded(
            child: async.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(
                message: errorText(context, e),
                retryLabel: t.retry,
                onRetry: () => ref.invalidate(_openAppointmentsProvider),
              ),
              data: (list) => list.isEmpty
                  ? Center(child: Text(t.coNoOpenAppts))
                  : ListView(
                      children: [
                        for (final a in list)
                          ListTile(
                            title: Text(a.customerName),
                            subtitle: Text(
                              [
                                a.number,
                                a.date,
                                a.services.map((s) => s.name).join(', '),
                              ].where((e) => e.isNotEmpty).join(' · '),
                            ),
                            trailing: Text(Money.format(a.total)),
                            onTap: () => Navigator.of(context).pop(a),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
