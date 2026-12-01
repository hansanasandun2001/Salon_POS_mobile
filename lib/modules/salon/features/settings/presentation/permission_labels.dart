import 'package:pos/l10n/app_localizations.dart';

/// Translated name of one permission key (the 15 web keys).
String permissionLabel(AppLocalizations t, String key) => switch (key) {
  'viewAppointments' => t.permViewAppointments,
  'createAppointments' => t.permCreateAppointments,
  'editCancelAppointments' => t.permEditCancelAppointments,
  'checkoutAppointments' => t.permCheckoutAppointments,
  'accessPosCheckout' => t.permAccessPosCheckout,
  'applyDiscounts' => t.permApplyDiscounts,
  'processRefunds' => t.permProcessRefunds,
  'reprintReceipts' => t.permReprintReceipts,
  'viewProducts' => t.permViewProducts,
  'manageInventory' => t.permManageInventory,
  'manageServices' => t.permManageServices,
  'viewCustomers' => t.permViewCustomers,
  'manageCustomers' => t.permManageCustomers,
  'viewFinancialLedger' => t.permViewFinancialLedger,
  'manageStaff' => t.permManageStaff,
  _ => key,
};

String permissionGroupLabel(AppLocalizations t, String group) =>
    switch (group) {
      'appointments' => t.pgAppointments,
      'pos' => t.pgPos,
      'inventory' => t.pgInventory,
      _ => t.pgCustomers,
    };
