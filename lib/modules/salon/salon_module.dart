import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_screen.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/modules/salon/salon_tab_placeholder.dart';

/// The salon POS. Tab screens are placeholders until Phase 3.
class SalonModule extends PosModule {
  const SalonModule();

  static const dashboardPath = '/salon/dashboard';
  static const appointmentsPath = '/salon/appointments';
  static const checkoutPath = '/salon/checkout';
  static const customersPath = '/salon/customers';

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
      label: (c) => AppLocalizations.of(c).navDashboard,
      permission: SalonPermissions.dashboardView,
    ),
    NavItem(
      path: appointmentsPath,
      icon: Icons.event_outlined,
      selectedIcon: Icons.event_rounded,
      label: (c) => AppLocalizations.of(c).navAppointments,
      permission: SalonPermissions.appointmentsView,
    ),
    NavItem(
      path: checkoutPath,
      icon: Icons.point_of_sale_outlined,
      selectedIcon: Icons.point_of_sale_rounded,
      label: (c) => AppLocalizations.of(c).navCheckout,
      permission: SalonPermissions.checkoutCreate,
    ),
    NavItem(
      path: customersPath,
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
      label: (c) => AppLocalizations.of(c).navCustomers,
      permission: SalonPermissions.customersView,
    ),
  ];

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: dashboardPath,
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: DashboardScreen()),
    ),
    for (final item in bottomNav.where((i) => i.path != dashboardPath))
      GoRoute(
        path: item.path,
        pageBuilder: (context, state) => NoTransitionPage(
          child: SalonTabPlaceholder(
            title: item.label(context),
            icon: item.selectedIcon,
          ),
        ),
      ),
  ];
}
