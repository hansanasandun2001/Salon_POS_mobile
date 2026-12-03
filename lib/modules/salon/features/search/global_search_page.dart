import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/slow_server_hint.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';
import 'package:pos/modules/salon/features/search/search_providers.dart';
import 'package:pos/modules/salon/salon_module.dart';

/// Full-screen search from the header (web global search): quick pages,
/// then from 2 characters (300 ms after typing) results grouped as
/// Appointments, Customers, Web Orders, Products, Services. A tap opens the
/// right screen through its deep link. Permission and plan locks apply.
class GlobalSearchPage extends ConsumerStatefulWidget {
  const GlobalSearchPage({super.key});

  @override
  ConsumerState<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends ConsumerState<GlobalSearchPage> {
  final _controller = TextEditingController();
  Timer? _timer;
  String _q = '';

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _timer?.cancel();
    _timer = Timer(
      const Duration(milliseconds: 300),
      () => setState(() => _q = v.trim()),
    );
  }

  /// Closes the search and opens [location] (path + deep-link query).
  void _open(String path, [Map<String, String> query = const {}]) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(
      Uri(path: path, queryParameters: query.isEmpty ? null : query).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final perms = ref.watch(permissionsProvider);
    const module = SalonModule();
    bool open(String path) {
      final f = SalonModule.planFeatureFor(path);
      return perms.can(module.permissionFor(path)) &&
          (f == null || ref.watch(planAllowsProvider(f)));
    }

    final quick = <(String, IconData, String)>[
      (t.navCheckout, Icons.point_of_sale_rounded, SalonModule.checkoutPath),
      (t.navAppointments, Icons.event_outlined, SalonModule.appointmentsPath),
      (t.navCustomers, Icons.people_outline_rounded, SalonModule.customersPath),
      (t.navWebOrders, Icons.shopping_bag_outlined, SalonModule.ordersPath),
      (t.navProducts, Icons.inventory_2_outlined, SalonModule.productsPath),
      (t.navServices, Icons.content_cut_rounded, SalonModule.servicesPath),
      (t.navLedger, Icons.menu_book_outlined, SalonModule.incomePath),
      (t.navSettings, Icons.settings_outlined, SalonModule.settingsPath),
    ].where((e) => open(e.$3)).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          // The header is plum in light and dark mode: white text.
          style: AppTextStyles.body.copyWith(color: AppColors.onBrand),
          cursorColor: AppColors.onBrand,
          decoration: InputDecoration(
            hintText: t.searchHint,
            hintStyle: AppTextStyles.body.copyWith(
              color: AppColors.onBrandMuted,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: t.searchClear,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(() {
                _controller.clear();
                _q = '';
              }),
            ),
        ],
      ),
      body: _q.length < 2
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                Text(t.searchQuickPages, style: AppTextStyles.section),
                const SizedBox(height: AppSpacing.sm),
                for (final p in quick)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(p.$2),
                    title: Text(p.$1),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _open(p.$3),
                  ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  t.searchMinChars,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            )
          : _results(t),
    );
  }

  /// Every allowed group loads on its own and appears as soon as it is
  /// ready; a thin bar + "server is slow" hint while any is still loading.
  Widget _results(AppLocalizations t) {
    final groups = SearchGroup.values
        .where((g) => ref.watch(searchGroupAllowedProvider(g)))
        .toList();
    final values = {
      for (final g in groups) g: ref.watch(searchGroupProvider((g, _q))),
    };
    final loading = values.values.any((v) => v.isLoading);
    final nothing = values.values.every((v) => (v.value ?? const []).isEmpty);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        if (loading) const LinearProgressIndicator(),
        SlowServerHint(waiting: loading, message: t.serverSlowWait),
        for (final g in groups) ..._group(t, g, values[g]!),
        if (!loading && nothing)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              t.searchNoResults(_q),
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
            ),
          ),
      ],
    );
  }

  List<Widget> _group(
    AppLocalizations t,
    SearchGroup g,
    AsyncValue<List<Object>> v,
  ) {
    final label = switch (g) {
      SearchGroup.appointments => t.navAppointments,
      SearchGroup.customers => t.navCustomers,
      SearchGroup.orders => t.navWebOrders,
      SearchGroup.products => t.navProducts,
      SearchGroup.services => t.navServices,
    };
    Widget header() => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: Text(label, style: AppTextStyles.section),
    );
    // A failed group says so; the others still show.
    if (v.hasError && !v.hasValue) {
      return [
        header(),
        Text(
          errorText(context, v.error!),
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        ),
      ];
    }
    final items = v.value ?? const <Object>[];
    if (items.isEmpty) return const [];
    return [header(), for (final item in items) _row(t, item)];
  }

  Widget _row(AppLocalizations t, Object item) {
    Widget row(String title, String sub, String trailing, VoidCallback tap) =>
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: ListRowCard(
            title: title,
            subtitle: sub,
            trailing: trailing.isEmpty ? null : Text(trailing),
            onTap: tap,
          ),
        );
    return switch (item) {
      Appointment a => row(
        '${a.number} · ${a.customerName}',
        [a.date, a.customerPhone].where((e) => e.isNotEmpty).join(' · '),
        a.total > 0 ? Money.format(a.total) : '',
        () => _open(SalonModule.appointmentsPath, {
          'q': a.number.isNotEmpty ? a.number : a.customerName,
          'viewId': a.id,
        }),
      ),
      Customer c => row(
        c.name,
        [
          c.phone,
          if (c.otherNames.isNotEmpty) t.customerAlso(c.otherNames.join(', ')),
        ].where((e) => e.isNotEmpty).join(' · '),
        '',
        () => _open(SalonModule.customersPath, {
          'q': c.phone.isNotEmpty ? c.phone : c.name,
        }),
      ),
      WebOrder o => row(
        '#${o.number} · ${o.customerName}',
        o.customerPhone,
        Money.format(o.total),
        () => _open(SalonModule.ordersPath, {'q': o.number, 'viewId': o.id}),
      ),
      Product p => row(
        p.name,
        p.sku,
        Money.format(p.sellingPrice),
        () => _open(SalonModule.productsPath, {'q': p.name}),
      ),
      ServiceItem s => row(
        s.name,
        s.category,
        Money.format(s.price),
        () => _open(SalonModule.servicesPath, {'q': s.name}),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
