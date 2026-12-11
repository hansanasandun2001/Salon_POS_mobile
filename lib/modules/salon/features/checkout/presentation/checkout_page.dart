import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/platform/sync/sync_providers.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/state/blocking_task.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/core/widgets/app_phone_field.dart';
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
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_notes_card.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_order_mode_card.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_payments_card.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/modules/salon/shared/catalog_providers.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

export 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart'
    show checkoutRepositoryProvider;

/// POS Terminal ("Salon POS Checkout" on the web, WEB_REFERENCE 3.2 / 3.11).
/// As a tab ([embedded]) it is a walk-in sale that can load an appointment;
/// pushed from an appointment it checks that booking out.
/// Phone layout: one scrolling column + sticky Grand Total / Complete bar.
/// Online, or offline (walk-in / appointment, cash / card): saved on the phone
/// and synced later (docs/OFFLINE_SYNC.md). Never a fake server invoice.
class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({
    super.key,
    this.appointment,
    this.webOrder,
    this.embedded = false,
  });

  final Appointment? appointment;

  /// Opened from Web Orders: the order's items are put in the cart.
  final WebOrder? webOrder;
  final bool embedded;

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _discount = TextEditingController();
  final _paid = TextEditingController();
  final _notes = TextEditingController();
  List<CartLine> _lines = [];
  WebOrder? _order;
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
    final o = widget.webOrder;
    if (o != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _bindOrder(o));
    }
  }

  /// Web order → cart (web use-checkout.ts `bindOrder`). Refuses completed
  /// / cancelled orders with the web's messages.
  Future<void> _bindOrder(WebOrder o) async {
    final t = AppLocalizations.of(context);
    if (o.status == WebOrderStatus.completed) {
      AppSnack.success(context, t.orderAlreadyDone(o.number));
      return;
    }
    if (o.status == WebOrderStatus.cancelled) {
      AppSnack.success(context, t.orderWasCancelled(o.number));
      return;
    }
    List<CartLine> stock = const [];
    try {
      stock = await ref.read(productLinesProvider.future);
    } catch (_) {
      // Prices come from the order; only SKU / stock limits are missing.
    }
    if (!mounted) return;
    setState(() {
      _picked = null;
      _order = o;
      _name.text = o.customerName;
      _phone.text = Phone.sanitizePhoneInput(
        Phone.normalizePhoneKey(o.customerPhone),
      );
      _notes.text = webOrderCheckoutNotes(o);
      _lines = [
        for (final i in o.items)
          () {
            final p = stock.where((l) => l.id == i.productId).firstOrNull;
            return CartLine(
              id: i.productId,
              name: i.name,
              unitPrice: i.unitPrice > 0 ? i.unitPrice : (p?.unitPrice ?? 0),
              isProduct: true,
              quantity: i.quantity,
              maxQuantity: p?.maxQuantity,
              category: p?.category ?? '',
              sku: p?.sku ?? '',
            );
          }(),
      ];
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _discount.dispose();
    _paid.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _fillCustomer(Appointment a) {
    _name.text = a.customerName;
    _phone.text = a.customerPhone;
  }

  /// The phone is optional, but a typed one must be a Sri Lankan number.
  bool get _phoneOk => AppPhoneField.isOk(_phone.text, required: false);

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
    if (a.isFutureDate()) {
      AppSnack.success(
        context,
        AppLocalizations.of(context).apptScheduledRefuse(a.date),
      );
      return;
    }
    setState(() {
      _picked = a;
      _order = null;
      _includeAppointment = true;
      _fillCustomer(a);
    });
    AppSnack.success(context, AppLocalizations.of(context).coApptLoaded);
  }

  void _clearAll() => setState(() {
    _picked = null;
    _order = null;
    _includeAppointment = true;
    _lines = [];
    _method = 'cash';
    _submitting = false;
    for (final c in [_discount, _paid, _name, _phone, _notes]) {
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

  /// Offline sales are allowed for walk-in and appointment sales paid by
  /// cash or card (owner decision); web orders need the internet.
  bool get _offlineAllowed =>
      widget.webOrder == null &&
      _order == null &&
      offlineMethods.contains(_method);

  CheckoutRequest _request(CartTotals totals) => CheckoutRequest(
    appointmentId: _appt?.id,
    customerName: _name.text.trim(),
    customerPhone: Phone.formatCleanPhone(_phone.text),
    includeAppointmentServices: _appt != null && _includeAppointment,
    services: _lines.where((l) => !l.isProduct).toList(),
    products: _lines.where((l) => l.isProduct).toList(),
    discount: totals.discount,
    method: _method,
    paid: totals.paid,
    notes: _notes.text,
    orderId: _order?.id,
    customerId: _order?.customerId,
  );

  /// Receipt lines of an offline sale (the server makes them when online).
  List<InvoiceItem> _receiptItems() => [
    if (_appt != null && _includeAppointment)
      for (final s in _appt!.services)
        InvoiceItem(
          name: s.name,
          quantity: s.quantity,
          unitPrice: s.unitPrice,
          total: s.unitPrice * s.quantity,
        ),
    for (final l in _lines)
      InvoiceItem(
        name: l.name,
        quantity: l.quantity,
        unitPrice: l.unitPrice,
        total: l.total,
      ),
  ];

  Future<Invoice> _saveOffline(CheckoutRequest request, CartTotals totals) {
    final store = ref.read(offlineCheckoutStoreProvider);
    if (store == null) {
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        message: 'Not signed in.',
      );
    }
    return store.save(request, items: _receiptItems(), totals: totals);
  }

  Future<void> _submit() async {
    final totals = _totals;
    if (!totals.canComplete || !_phoneOk || _submitting) return;
    setState(() => _submitting = true);
    final busy = ref.read(blockingTaskProvider.notifier)..set(true);
    final request = _request(totals);
    final online = ref.read(isOnlineProvider).value ?? true;
    try {
      Invoice invoice;
      if (!online && _offlineAllowed) {
        invoice = await _saveOffline(request, totals);
      } else {
        try {
          invoice = await ref
              .read(checkoutRepositoryProvider)
              .submit(
                appointmentId: request.appointmentId,
                customerName: request.customerName,
                customerPhone: request.customerPhone,
                includeAppointmentServices: request.includeAppointmentServices,
                services: request.services,
                products: request.products,
                discount: request.discount,
                method: request.method,
                paid: request.paid,
                notes: request.notes,
                orderId: request.orderId,
                customerId: request.customerId,
              );
        } on ApiException catch (e) {
          // No connection at all = the server never got it: keep the sale
          // offline. A timeout is NOT saved (the server may have it).
          if (e.type != ApiErrorType.network || !_offlineAllowed) rethrow;
          invoice = await _saveOffline(request, totals);
        }
      }
      if (invoice.isOffline) {
        // Local stock went down; try to send it at once.
        ref.invalidate(productLinesProvider);
        ref.read(syncRunnerProvider.notifier).syncSoon();
      } else {
        // Stock and open appointments changed on the server.
        ref
          ..invalidate(sellableProductsProvider)
          ..invalidate(openAppointmentsProvider);
      }
      busy.set(false);
      // Light tap on the phone: the bill is saved.
      unawaited(HapticFeedback.lightImpact());
      final fromOrder = widget.webOrder != null && _order != null;
      if (!mounted) return;
      final fromAppointment = widget.appointment != null;
      await pushPage<void>(
        context,
        ReceiptPage(
          invoice: invoice,
          change: totals.change,
          fromPos: !fromAppointment && !fromOrder,
        ),
      );
      if (!mounted) return;
      if (fromAppointment || fromOrder) {
        Navigator.of(context).pop(true);
      } else {
        _clearAll();
      }
    } catch (e) {
      busy.set(false);
      unawaited(HapticFeedback.mediumImpact());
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
    final order = _order;
    const gap = SizedBox(height: AppSpacing.md);

    // No leaving half-way through a payment (the shell checks
    // blockingTaskProvider for the POS tab).
    return PopScope(
      canPop: !_submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppSnack.info(context, t.busyPleaseWait);
      },
      child: Scaffold(
        appBar: widget.embedded
            ? ShellHeaderBar(title: t.navCheckout)
            : AppHeaderBar(
                title: widget.webOrder != null ? t.navCheckout : t.apptCheckout,
                leading: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
        bottomNavigationBar: PosBottomBar(
          grandTotal: totals.grandTotal,
          submitting: _submitting,
          onComplete:
              totals.canComplete && _phoneOk && (online || _offlineAllowed)
              ? _submit
              : null,
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            if (!online) ...[
              // Walk-in / appointment: sold offline, synced later.
              // Web orders (or bank / digital): need the internet.
              InfoBanner(
                message: _offlineAllowed ? t.coOfflineSaleNote : t.coOnlineOnly,
                kind: _offlineAllowed ? BannerKind.info : BannerKind.warning,
              ),
              gap,
            ],
            if (order != null)
              PosOrderModeCard(
                order: order,
                enabled: enabled,
                onWalkIn: () => setState(() {
                  _order = null;
                  _lines = [];
                  _name.clear();
                  _phone.clear();
                  _notes.clear();
                }),
              )
            else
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
                onIncludeChanged: (v) =>
                    setState(() => _includeAppointment = v),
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
              onPhoneChanged: (_) => setState(() {}),
            ),
            gap,
            PosNotesCard(
              controller: _notes,
              enabled: enabled,
              onChanged: () => setState(() {}),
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
      ),
    );
  }
}
