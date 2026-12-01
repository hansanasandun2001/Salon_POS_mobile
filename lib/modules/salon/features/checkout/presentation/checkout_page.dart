import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/catalog_inline.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_customer_card.dart';
import 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/receipt_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/open_appointments_sheet.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_billing_card.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_bottom_bar.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_cart_card.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_mode_card.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_payments_card.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/modules/salon/shared/catalog_providers.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

export 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart'
    show checkoutRepositoryProvider;

/// POS Terminal ("Salon POS Checkout" on the web, WEB_REFERENCE 3.2 / 3.11).
/// As a tab ([embedded]) it is a walk-in sale that can load an appointment;
/// pushed from an appointment it checks that booking out.
/// Phone layout: one scrolling column + sticky Grand Total / Complete bar.
/// Online only (offline shows the real network error, never a fake invoice).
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

  Appointment? get _appt => widget.appointment ?? _picked;

  @override
  void initState() {
    super.initState();
    final a = _appt;
    if (a != null) _fillCustomer(a);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _discount.dispose();
    _paid.dispose();
    super.dispose();
  }

  void _fillCustomer(Appointment a) {
    _name.text = a.customerName;
    _phone.text = a.customerPhone;
  }

  static num _parse(TextEditingController c) =>
      num.tryParse(c.text.replaceAll(',', '').trim()) ?? 0;

  CartTotals get _totals => CartTotals(
    subtotal:
        ((_appt != null && _includeAppointment) ? _appt!.total : 0) +
        _lines.fold<num>(0, (a, l) => a + l.total),
    discount: _parse(_discount),
    paid: _parse(_paid),
  );

  static String _key(CartLine l) => '${l.isProduct ? 'p' : 's'}:${l.id}';

  void _addLine(CartLine line) {
    final i = _lines.indexWhere((l) => _key(l) == _key(line));
    if (i < 0) {
      setState(() => _lines = [..._lines, line]);
    } else {
      _setQty(i, _lines[i].quantity + 1);
    }
  }

  void _setQty(int i, int q) {
    final l = _lines[i];
    if (q <= 0) {
      setState(() => _lines = [..._lines]..removeAt(i));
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
    setState(() => _lines = [..._lines]..[i] = l.withQuantity(q));
  }

  Future<void> _loadAppointment() async {
    final a = await pickOpenAppointment(context);
    if (a == null || !mounted) return;
    setState(() {
      _picked = a;
      _includeAppointment = true;
      _fillCustomer(a);
    });
    AppSnack.success(context, AppLocalizations.of(context).coApptLoaded);
  }

  void _clearAll() => setState(() {
    _picked = null;
    _includeAppointment = true;
    _lines = [];
    _method = 'cash';
    _submitting = false;
    for (final c in [_discount, _paid, _name, _phone]) {
      c.clear();
    }
  });

  Future<void> _reset() async {
    final t = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: t.coResetPos,
      message: t.coResetConfirm,
      confirmLabel: t.coResetPos,
    );
    if (ok && mounted) _clearAll();
  }

  Future<void> _submit() async {
    final totals = _totals;
    if (!totals.canComplete || _submitting) return;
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
      // Stock and open appointments changed on the server.
      ref
        ..invalidate(sellableProductsProvider)
        ..invalidate(openAppointmentsProvider);
      if (!mounted) return;
      final fromAppointment = widget.appointment != null;
      await pushPage<void>(
        context,
        ReceiptPage(
          invoice: invoice,
          change: totals.change,
          fromPos: !fromAppointment,
        ),
      );
      if (!mounted) return;
      if (fromAppointment) {
        Navigator.of(context).pop(true);
      } else {
        _clearAll();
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
    final perms = ref.watch(permissionsProvider);
    final online = ref.watch(isOnlineProvider).value ?? true;
    final totals = _totals;
    final enabled = !_submitting;
    final fixedAppt = widget.appointment != null;
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      appBar: widget.embedded
          ? ShellHeaderBar(title: t.navCheckout)
          : AppHeaderBar(
              title: t.apptCheckout,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
      bottomNavigationBar: PosBottomBar(
        grandTotal: totals.grandTotal,
        submitting: _submitting,
        onComplete: totals.canComplete && online ? _submit : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          if (!online) ...[
            InfoBanner(message: t.coOnlineOnly, kind: BannerKind.warning),
            gap,
          ],
          PosModeCard(
            appointment: _appt,
            includeServices: _includeAppointment,
            enabled: enabled,
            onLoad: fixedAppt ? null : _loadAppointment,
            onClear: fixedAppt
                ? null
                : () => setState(() {
                    _picked = null;
                    _name.clear();
                    _phone.clear();
                  }),
            onIncludeChanged: (v) => setState(() => _includeAppointment = v),
          ),
          gap,
          CatalogInline(
            enabled: enabled,
            onAdd: _addLine,
            inCart: {for (final l in _lines) _key(l): l.quantity},
          ),
          gap,
          PosCartCard(lines: _lines, enabled: enabled, onQuantity: _setQty),
          gap,
          PosCustomerCard(
            name: _name,
            phone: _phone,
            enabled: enabled && _appt == null,
          ),
          gap,
          PosBillingCard(
            totals: totals,
            discount: _discount,
            canDiscount: perms.can(SalonPermissions.discountsApply),
            enabled: enabled,
            onChanged: () => setState(() {}),
          ),
          gap,
          PosPaymentsCard(
            totals: totals,
            method: _method,
            paid: _paid,
            enabled: enabled,
            onMethod: (m) => setState(() => _method = m),
            onChanged: () => setState(() {}),
          ),
          if (!fixedAppt) ...[
            gap,
            OutlinedButton.icon(
              onPressed: enabled ? _reset : null,
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(t.coResetPos),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
