/// Salon permission keys. These are the REAL camelCase keys the web app uses
/// (docs/API.md). The full list is still asked (docs/BACKEND_QUESTIONS.md);
/// change only here when it arrives.
class SalonPermissions {
  const SalonPermissions._();

  /// The dashboard tab is open to every logged-in user. What it SHOWS is
  /// filtered by the keys below (money cards need [ledgerView], etc.).
  static const String? dashboardView = null;

  static const appointmentsView = 'viewAppointments';
  static const checkoutCreate = 'accessPosCheckout';
  static const customersView = 'viewCustomers';
  static const productsView = 'viewProducts';
  static const staffManage = 'manageStaff';
  static const servicesManage = 'manageServices';
  static const ledgerView = 'viewFinancialLedger';

  // Finer keys from the web permission editor (docs/WEB_REFERENCE.md 2.2).
  // The web never checks them; the app does, so staff cannot see buttons the
  // owner did not allow. Owner always passes.
  static const appointmentsCreate = 'createAppointments';
  static const appointmentsEdit = 'editCancelAppointments';
  static const customersManage = 'manageCustomers';
  static const inventoryManage = 'manageInventory';
  static const discountsApply = 'applyDiscounts';
  static const refundsProcess = 'processRefunds';

  /// The 15 keys of the web permission matrix, grouped like the web screen
  /// (docs/WEB_REFERENCE.md 2.2 and 3.8.2).
  static const Map<String, List<String>> matrixGroups = {
    'appointments': [
      'viewAppointments',
      'createAppointments',
      'editCancelAppointments',
      'checkoutAppointments',
    ],
    'pos': [
      'accessPosCheckout',
      'applyDiscounts',
      'processRefunds',
      'reprintReceipts',
    ],
    'inventory': ['viewProducts', 'manageInventory', 'manageServices'],
    'customers': [
      'viewCustomers',
      'manageCustomers',
      'viewFinancialLedger',
      'manageStaff',
    ],
  };
}
