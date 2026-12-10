import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_outbox_handler.dart';
import 'package:pos/modules/salon/features/customers/data/customer_outbox_handler.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/modules/salon/features/checkout/data/offline_checkout.dart';
import 'package:pos/modules/salon/features/checkout/presentation/receipt_page.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_screen.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';
import 'package:pos/modules/salon/features/customers/presentation/customers_screen.dart';
import 'package:pos/modules/salon/features/notifications/notifications_feature.dart';
import 'package:pos/modules/salon/features/packages/packages_feature.dart';
import 'package:pos/modules/salon/features/orders/presentation/orders_screen.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';
import 'package:pos/modules/salon/features/search/global_search_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/settings_screen.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_screen.dart';
import 'package:pos/modules/salon/features/services/presentation/services_screen.dart';
import 'package:pos/modules/salon/features/staff/presentation/staff_screen.dart';
import 'package:pos/modules/salon/features/products/presentation/products_screen.dart';
import 'package:pos/modules/salon/features/ledger/presentation/ledger_screens.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/modules/salon/salon_tab_placeholder.dart';

/// The salon POS. Tab screens are placeholders until Phase 3.
class SalonModule extends PosModule {
  const SalonModule();

  static const dashboardPath = '/salon/dashboard';
  static const appointmentsPath = '/salon/appointments';
  static const checkoutPath = '/salon/checkout';
  static const customersPath = '/salon/customers';
  static const servicesPath = '/salon/services';
  static const staffPath = '/salon/staff';
  static const productsPath = '/salon/products';
  static const ordersPath = '/salon/orders';
  static const ledgerPath = '/salon/ledger';
  static const incomePath = '/salon/ledger/income';
  static const expensesPath = '/salon/ledger/expenses';
  static const transactionsPath = '/salon/ledger/transactions';
  static const settingsPath = '/salon/settings';
  static const packagesPath = '/salon/packages';
  static const notificationsRoute = '/salon/notifications';

  @override
  String get id => 'salon';

  @override
  String get apiPrefix => '/api/v1/salon';

  @override
  String name(BuildContext context) => AppLocalizations.of(context).posSalon;

  @override
  IconData get icon => Icons.content_cut_rounded;

  @override
  bool get isAvailable => true;

  @override
  List<NavItem> get bottomNav => [
    NavItem(
      path: dashboardPath,
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      label: (c) => AppLocalizations.of(c).navDashboardShort,
      permission: SalonPermissions.dashboardView,
    ),
    // Web mobile bottom nav (C15): Dashboard, Appt, (POS: the app keeps it
    // as a tab, owner decision 2026-12-01), Products, then "More" (added by
    // the shell). Short labels so 5 tabs fit in si / ta too.
    NavItem(
      path: appointmentsPath,
      icon: Icons.event_outlined,
      selectedIcon: Icons.event_rounded,
      label: (c) => AppLocalizations.of(c).navAppointmentsShort,
      permission: SalonPermissions.appointmentsView,
    ),
    NavItem(
      path: checkoutPath,
      icon: Icons.point_of_sale_outlined,
      selectedIcon: Icons.point_of_sale_rounded,
      label: (c) => AppLocalizations.of(c).navPosShort,
      permission: SalonPermissions.checkoutCreate,
    ),
    NavItem(
      path: productsPath,
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
      label: (c) => AppLocalizations.of(c).navProductsShort,
      permission: SalonPermissions.productsView,
    ),
  ];

  /// Offline senders: sales (and offline customers, see the customers feature).
  @override
  List<OutboxHandler> get outboxHandlers => const [
    SalonCustomerHandler(),
    SalonCheckoutHandler(),
  ];

  @override
  Widget? offlineBillView(OutboxRow row) {
    final receipt = row.receiptJson;
    if (row.type != salonCheckoutType || receipt == null) return null;
    return ReceiptPage(
      invoice: OfflineCheckoutStore.receiptOf(row.id, row.localNumber, receipt),
      change: 0,
    );
  }

  @override
  num? offlineBillAmount(OutboxRow row) {
    final receipt = row.receiptJson;
    if (row.type != salonCheckoutType || receipt == null) return null;
    return OfflineCheckoutStore.receiptOf(
      row.id,
      row.localNumber,
      receipt,
    ).total;
  }

  @override
  String? pushPath(String type) => switch (type) {
    'appointment' => appointmentsPath,
    'web_order' => ordersPath,
    'low_stock' => productsPath,
    _ => null,
  };

  @override
  String? get notificationsPath => notificationsRoute;

  @override
  Widget Function()? get globalSearch => GlobalSearchPage.new;

  /// Plan feature that locks [path] (null = never locked).
  static PlanFeature? planFeatureFor(String path) => _planFeature[path];

  @override
  ProviderListenable<int> get unreadBadge => unreadNotificationsProvider;

  @override
  String? get posTerminalPath => checkoutPath;

  @override
  String? get posTerminalPermission => SalonPermissions.checkoutCreate;

  /// Same order and words as the web sidebar. Screens that are not built
  /// yet open the "Coming soon" page.
  @override
  List<DrawerItem> get drawerItems => [
    DrawerItem(
      path: dashboardPath,
      icon: Icons.dashboard_outlined,
      label: (c) => AppLocalizations.of(c).navDashboard,
      permission: SalonPermissions.dashboardView,
    ),
    DrawerItem(
      path: appointmentsPath,
      icon: Icons.event_outlined,
      label: (c) => AppLocalizations.of(c).navAppointments,
      permission: SalonPermissions.appointmentsView,
    ),
    DrawerItem(
      path: servicesPath,
      icon: Icons.content_cut_rounded,
      label: (c) => AppLocalizations.of(c).navServices,
      permission: SalonPermissions.servicesManage,
    ),
    DrawerItem(
      path: customersPath,
      icon: Icons.people_outline_rounded,
      label: (c) => AppLocalizations.of(c).navCustomers,
      permission: SalonPermissions.customersView,
    ),
    DrawerItem(
      path: staffPath,
      icon: Icons.badge_outlined,
      label: (c) => AppLocalizations.of(c).navStaff,
      permission: SalonPermissions.staffManage,
    ),
    DrawerItem(
      path: productsPath,
      icon: Icons.inventory_2_outlined,
      label: (c) => AppLocalizations.of(c).navProducts,
      permission: SalonPermissions.productsView,
    ),
    DrawerItem(
      path: ordersPath,
      icon: Icons.shopping_bag_outlined,
      label: (c) => AppLocalizations.of(c).navWebOrders,
      permission: SalonPermissions.productsView,
    ),
    DrawerItem(
      path: ledgerPath,
      icon: Icons.menu_book_outlined,
      label: (c) => AppLocalizations.of(c).navLedger,
      permission: SalonPermissions.ledgerView,
      children: [
        DrawerItem(
          path: incomePath,
          icon: Icons.trending_up_rounded,
          label: (c) => AppLocalizations.of(c).navIncome,
          permission: SalonPermissions.ledgerView,
        ),
        DrawerItem(
          path: expensesPath,
          icon: Icons.trending_down_rounded,
          label: (c) => AppLocalizations.of(c).navExpenses,
          permission: SalonPermissions.ledgerView,
        ),
      ],
    ),
  ];

  @override
  List<DrawerItem> get drawerFooterItems => [
    DrawerItem(
      path: settingsPath,
      icon: Icons.settings_outlined,
      label: (c) => AppLocalizations.of(c).navSettings,
      // Open to everyone: the Security section is for every user. The
      // cards inside need manageStaff (same as the web).
    ),
    DrawerItem(
      path: packagesPath,
      icon: Icons.auto_awesome_outlined,
      label: (c) => AppLocalizations.of(c).navPackages,
    ),
  ];

  /// Every page that has no real screen yet.
  Iterable<DrawerItem> get _comingSoonPages sync* {
    Iterable<DrawerItem> flat(List<DrawerItem> items) sync* {
      for (final i in items) {
        yield i;
        yield* flat(i.children);
      }
    }

    final seen = <String>{..._screens.keys};
    final all = [...flat(drawerItems), ...flat(drawerFooterItems)];
    for (final i in all) {
      if (seen.add(i.path)) yield i;
    }
    // Bottom-nav tabs that are not in the drawer (POS Terminal).
    for (final n in bottomNav) {
      if (seen.add(n.path)) {
        yield DrawerItem(path: n.path, icon: n.icon, label: n.label);
      }
    }
  }

  /// Pages that have a real screen. Add one line per finished feature.
  /// Query parameters are deep links (global search): `q` = search text,
  /// `viewId` = open that record, `stock=low` = low-stock products.
  static final Map<String, Widget Function(Map<String, String> q)> _screens = {
    dashboardPath: (_) => const DashboardScreen(),
    customersPath: (q) => CustomersScreen(
      key: ValueKey('cust${q['q']}'),
      initialQuery: q['q'] ?? '',
    ),
    settingsPath: (_) => const SettingsScreen(),
    packagesPath: (_) => const PackagesScreen(),
    notificationsRoute: (_) => const NotificationsScreen(),
    appointmentsPath: (q) => AppointmentsScreen(
      key: ValueKey('appt${q['q']}${q['viewId']}'),
      initialQuery: q['q'] ?? '',
      viewId: q['viewId'],
    ),
    checkoutPath: (_) => const CheckoutPage(embedded: true),
    ledgerPath: (_) => const IncomeScreen(),
    incomePath: (_) => const IncomeScreen(),
    expensesPath: (_) => const ExpensesScreen(),
    transactionsPath: (_) => const TransactionsScreen(),
    productsPath: (q) => ProductsScreen(
      key: ValueKey('prod${q['q']}${q['stock']}'),
      initialQuery: q['q'] ?? '',
      lowStockOnly: q['stock'] == 'low',
    ),
    ordersPath: (q) => OrdersScreen(
      key: ValueKey('ord${q['q']}${q['viewId']}'),
      initialQuery: q['q'] ?? '',
      viewId: q['viewId'],
    ),
    staffPath: (_) => const StaffScreen(),
    servicesPath: (q) => ServicesScreen(
      key: ValueKey('svc${q['q']}'),
      initialQuery: q['q'] ?? '',
    ),
  };

  /// Pages the subscription plan can lock (web rules, WEB_REFERENCE §2.5).
  /// A locked page shows the "Upgrade Package" view instead.
  static const Map<String, PlanFeature> _planFeature = {
    appointmentsPath: PlanFeature.appointments,
    checkoutPath: PlanFeature.pos,
    servicesPath: PlanFeature.services,
    productsPath: PlanFeature.products,
    ordersPath: PlanFeature.webOrders,
    customersPath: PlanFeature.customers,
    staffPath: PlanFeature.staff,
    ledgerPath: PlanFeature.ledger,
    incomePath: PlanFeature.ledger,
    transactionsPath: PlanFeature.ledger,
    expensesPath: PlanFeature.expenses,
  };

  @override
  List<RouteBase> get routes => [
    for (final e in _screens.entries)
      GoRoute(
        path: e.key,
        pageBuilder: (context, state) {
          final feature = _planFeature[e.key];
          return NoTransitionPage(
            child: feature == null
                ? e.value(state.uri.queryParameters)
                : PlanGate(
                    feature: feature,
                    child: e.value(state.uri.queryParameters),
                  ),
          );
        },
      ),
    for (final item in _comingSoonPages)
      GoRoute(
        path: item.path,
        pageBuilder: (context, state) => NoTransitionPage(
          child: SalonTabPlaceholder(
            title: item.label(context),
            icon: item.icon,
          ),
        ),
      ),
  ];
}
