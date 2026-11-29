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
}
