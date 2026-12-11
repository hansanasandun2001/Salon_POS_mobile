// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Salora POS';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSinhala => 'සිංහල';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get search => 'Search';

  @override
  String get offlineMessage => 'You are offline';

  @override
  String pendingBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills waiting to sync',
      one: '1 bill waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'No internet connection.';

  @override
  String get noAccessTitle => 'No access';

  @override
  String get noAccessMessage =>
      'You do not have permission to open this page. Ask the owner.';

  @override
  String get posSalon => 'Salon';

  @override
  String get posRetail => 'Retail shop';

  @override
  String get posRestaurant => 'Restaurant';

  @override
  String get posUnknown => 'Other business';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navCheckout => 'POS Terminal';

  @override
  String get navCustomers => 'Customers';

  @override
  String get logout => 'Logout';

  @override
  String get profileName => 'Name';

  @override
  String get profileBusiness => 'Business';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginFieldRequired => 'This field is required';

  @override
  String get fieldEmailInvalid => 'Enter a valid email address';

  @override
  String get loginInvalidCredentials => 'Wrong email or password';

  @override
  String get loginOffline => 'No internet connection. Please try again.';

  @override
  String get loginFailed => 'Could not sign in. Please try again.';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to your salon workspace.';

  @override
  String get loginForgot => 'Forgot password?';

  @override
  String get loginCreateAccount => 'Create a salon account';

  @override
  String get loginServerError => 'Server problem. Please try again later.';

  @override
  String get brandTagline => 'Salon point of sale';

  @override
  String get languagePickerTitle => 'Choose your language';

  @override
  String get languagePickerSubtitle => 'You can change this later in Settings.';

  @override
  String get dashToday => 'Today';

  @override
  String get dashThisWeek => 'This Week';

  @override
  String get dashThisMonth => 'This Month';

  @override
  String get dashRevenue => 'Revenues';

  @override
  String get dashAppointments => 'Appointments';

  @override
  String get dashCustomers => 'Customers';

  @override
  String get dashSoldProducts => 'Sold Products';

  @override
  String get dashOrdersChart => 'Orders Based on Services';

  @override
  String get dashTopServices => 'Top Services';

  @override
  String get dashTopProducts => 'Top Products';

  @override
  String get dashPaymentTypes => 'Payment Types';

  @override
  String get dashNoAccessTitle => 'Nothing to show';

  @override
  String get dashNoAccessMessage =>
      'Your account cannot see dashboard numbers. Ask the owner.';

  @override
  String get dashProductOrdersChart => 'Orders Based on Products';

  @override
  String get dashChoosePeriod => 'Choose period';

  @override
  String get dashSectionEmpty => 'No data for this period';

  @override
  String get dashSectionError => 'Could not load this section';

  @override
  String get dashThisYear => 'This Year';

  @override
  String get dashLast7Days => 'Last 7 Days';

  @override
  String get dashLast30Days => 'Last 30 Days';

  @override
  String get comingSoonMessage =>
      'We are building this screen. It will arrive in an update soon.';

  @override
  String get navServices => 'Services';

  @override
  String get navStaff => 'Staff';

  @override
  String get navProducts => 'Products';

  @override
  String get navLedger => 'Ledger';

  @override
  String get navIncome => 'Income';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navSettings => 'Settings';

  @override
  String get navPackages => 'Packages';

  @override
  String get navPosTerminal => 'POS Terminal';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navMenu => 'Menu';

  @override
  String get navProfile => 'Profile';

  @override
  String get dashSummary => 'Summary';

  @override
  String dashTotalBookings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings',
      one: '1 booking',
    );
    return 'Total: $_temp0';
  }

  @override
  String dashTotalSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
    );
    return 'Total: $_temp0';
  }

  @override
  String get dashChangeNew => 'New';

  @override
  String get dashVsYesterday => 'vs yesterday';

  @override
  String get dashVsLastWeek => 'vs last week';

  @override
  String get dashVsLastMonth => 'vs last month';

  @override
  String get dashVsLastYear => 'vs last year';

  @override
  String get dashVsPrev7Days => 'vs previous 7 days';

  @override
  String get dashVsPrev30Days => 'vs previous 30 days';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonDeleted => 'Deleted';

  @override
  String get commonActive => 'Active';

  @override
  String get commonInactive => 'Inactive';

  @override
  String get commonAll => 'All';

  @override
  String get commonName => 'Name';

  @override
  String get commonPhone => 'Phone';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonNotes => 'Notes';

  @override
  String get commonDate => 'Date';

  @override
  String get commonTime => 'Time';

  @override
  String get commonAmount => 'Amount';

  @override
  String get commonCategory => 'Category';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonRequired => 'This field is required';

  @override
  String get commonInvalidNumber => 'Enter a valid number';

  @override
  String get commonInvalidPhone => 'Enter a valid phone number';

  @override
  String get commonNoResults => 'No results';

  @override
  String get commonNoResultsMessage => 'Try a different search or filter.';

  @override
  String get commonLoadMoreFailed => 'Could not load more. Tap to retry.';

  @override
  String get errorForbidden => 'You do not have permission for this.';

  @override
  String get confirmDeleteTitle => 'Delete this item?';

  @override
  String get confirmDeleteMessage => 'This cannot be undone.';

  @override
  String get commonOptional => 'Optional';

  @override
  String get customerAdd => 'Add customer';

  @override
  String get customerEdit => 'Edit customer';

  @override
  String get customerSearch => 'Search by name or phone';

  @override
  String get customerGender => 'Gender';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderOther => 'Other';

  @override
  String get genderPreferNot => 'Prefer not to say';

  @override
  String get customerVisits => 'Visits';

  @override
  String get customerSpent => 'Total spent';

  @override
  String get customerLastVisit => 'Last visit';

  @override
  String get customerHistory => 'Visit history';

  @override
  String get customerNoHistory => 'No visits yet';

  @override
  String get customerNone => 'No customers yet';

  @override
  String get customerNoneMessage => 'Tap Add to create the first customer.';

  @override
  String get customerStatTotal => 'Customers';

  @override
  String get customerStatVisits => 'Total visits';

  @override
  String get customerStatRevenue => 'Revenue';

  @override
  String get customerStatAvg => 'Avg. spend';

  @override
  String get customerDeleteMessage =>
      'Are you sure you want to delete this customer record? This cannot be undone.';

  @override
  String get serviceAdd => 'Add service';

  @override
  String get serviceEdit => 'Edit service';

  @override
  String get serviceSearch => 'Search services';

  @override
  String get serviceDuration => 'Duration (minutes)';

  @override
  String get servicePrice => 'Price';

  @override
  String get serviceNone => 'No services yet';

  @override
  String get serviceNoneMessage => 'Tap Add to create your first service.';

  @override
  String get serviceDeleteMessage =>
      'Delete this service? Past appointments keep their records.';

  @override
  String serviceMinutes(String n) {
    return '$n min';
  }

  @override
  String get serviceStatTotal => 'Total services';

  @override
  String get serviceStatCategories => 'Categories';

  @override
  String get categoryNone => 'No category';

  @override
  String get staffAdd => 'Add staff';

  @override
  String get staffEdit => 'Edit staff';

  @override
  String get staffSearch => 'Search staff';

  @override
  String get staffRole => 'Role';

  @override
  String get staffCommission => 'Commission (%)';

  @override
  String get staffCanPos => 'Can use POS Terminal';

  @override
  String get staffPassword => 'Password (for staff login)';

  @override
  String get staffPasswordShort => 'At least 6 characters';

  @override
  String get staffNone => 'No staff yet';

  @override
  String get staffNoneMessage => 'Tap Add to create the first staff member.';

  @override
  String get staffDeleteMessage =>
      'Their POS access and appointment schedules will be permanently revoked.';

  @override
  String get staffStatusOnLeave => 'On leave';

  @override
  String get staffStatusBreak => 'On break';

  @override
  String get staffBio => 'Bio';

  @override
  String get productAdd => 'Add product';

  @override
  String get productEdit => 'Edit product';

  @override
  String get productSearch => 'Search products';

  @override
  String get productSku => 'SKU';

  @override
  String get productBrand => 'Brand';

  @override
  String get productCost => 'Cost price';

  @override
  String get productSelling => 'Selling price';

  @override
  String get productStock => 'Stock';

  @override
  String get productLowLevel => 'Low stock level';

  @override
  String get productSupplier => 'Supplier';

  @override
  String get productNone => 'No products yet';

  @override
  String get productNoneMessage => 'Tap Add to create your first product.';

  @override
  String get productDeleteMessage =>
      'Delete this product? This cannot be undone.';

  @override
  String get productInStock => 'In stock';

  @override
  String get productLowStock => 'Low stock';

  @override
  String get productOutOfStock => 'Out of stock';

  @override
  String get productStockIn => 'Stock in';

  @override
  String get productAdjust => 'Adjust stock';

  @override
  String get productQuantity => 'Quantity';

  @override
  String get productReason => 'Reason';

  @override
  String get productDamaged => 'Damaged';

  @override
  String get productLost => 'Lost';

  @override
  String get productCorrection => 'Correction';

  @override
  String productStockUnits(String n) {
    return '$n in stock';
  }

  @override
  String get navTransactions => 'Transactions';

  @override
  String get ledgerSearch => 'Search';

  @override
  String get ledgerDateRange => 'Date range';

  @override
  String get ledgerClearDates => 'Clear dates';

  @override
  String get incomeTotal => 'Total income';

  @override
  String get incomeService => 'Service income';

  @override
  String get incomeProduct => 'Product income';

  @override
  String get incomeNone => 'No income records';

  @override
  String get expenseTotal => 'Total expenses';

  @override
  String get expenseThisMonth => 'This month';

  @override
  String get expenseCategoryCount => 'Categories';

  @override
  String get expenseNone => 'No expenses yet';

  @override
  String get expenseNoneMessage => 'Tap Add to record an expense.';

  @override
  String get expenseAdd => 'Add expense';

  @override
  String get expenseEdit => 'Edit expense';

  @override
  String get expenseTitleField => 'Title';

  @override
  String get expensePayment => 'Payment method';

  @override
  String get expenseDeleteMessage =>
      'Delete this expense? This cannot be undone.';

  @override
  String get txCount => 'Transactions';

  @override
  String get txReceived => 'Received';

  @override
  String get txRefunded => 'Refunded';

  @override
  String get txNone => 'No transactions';

  @override
  String get txPayment => 'Payment';

  @override
  String get txRefund => 'Refund';

  @override
  String get txSuccessful => 'Successful';

  @override
  String get txFailed => 'Failed';

  @override
  String get payCash => 'Cash';

  @override
  String get payCard => 'Card';

  @override
  String get payBank => 'Bank transfer';

  @override
  String get payDigital => 'Digital / QR';

  @override
  String get typeService => 'Service';

  @override
  String get typeProduct => 'Product';

  @override
  String get apptAdd => 'New appointment';

  @override
  String get apptEdit => 'Edit appointment';

  @override
  String get apptSearch => 'Search by client, phone or number';

  @override
  String get apptNone => 'No appointments';

  @override
  String get apptNoneMessage =>
      'Try another day or status, or tap New to book one.';

  @override
  String get apptStatusOpen => 'Pending';

  @override
  String get apptStatusApproved => 'Confirmed';

  @override
  String get apptStatusInProgress => 'In progress';

  @override
  String get apptStatusDone => 'Completed';

  @override
  String get apptStatusCancelled => 'Cancelled';

  @override
  String get apptApprove => 'Approve';

  @override
  String get apptStart => 'Start service';

  @override
  String get apptComplete => 'Mark completed';

  @override
  String get apptNeedsPayment =>
      'Take payment with Checkout first, then it can be completed.';

  @override
  String get apptCancel => 'Cancel appointment';

  @override
  String get apptCancelReason => 'Reason (optional)';

  @override
  String get apptCancelConfirm => 'Cancel this appointment?';

  @override
  String get apptKeep => 'Keep it';

  @override
  String get apptCheckout => 'Checkout';

  @override
  String get apptServices => 'Services';

  @override
  String get apptSelectServices => 'Select services';

  @override
  String get apptNeedService => 'Select at least one service.';

  @override
  String get apptStaff => 'Staff';

  @override
  String get apptAnyStaff => 'Any staff';

  @override
  String get apptDuration => 'Duration';

  @override
  String get apptTotal => 'Total';

  @override
  String get apptAnyDay => 'All days';

  @override
  String get apptPickDay => 'Pick a day';

  @override
  String get apptListLoadFailed =>
      'Could not load the list of services or staff.';

  @override
  String get coIncludeAppt => 'Include the appointment services';

  @override
  String get coSubtotal => 'Subtotal';

  @override
  String get coDiscount => 'Discount (Rs.)';

  @override
  String get coDiscountTooBig => 'Discount cannot be more than the subtotal.';

  @override
  String get coGrandTotal => 'Grand Total';

  @override
  String get coPaidAmount => 'Amount paid';

  @override
  String get coBalance => 'Balance due';

  @override
  String get coChange => 'Change to return';

  @override
  String get coComplete => 'Complete Checkout';

  @override
  String get coFullRequired => 'Full payment is required to complete.';

  @override
  String get coOnlineOnly =>
      'This sale needs internet (web orders, bank or digital payment). Cash and card sales work offline.';

  @override
  String get coOutOfStock => 'Out of stock';

  @override
  String coOnlyUnits(String n) {
    return 'Only $n units available';
  }

  @override
  String get coReceipt => 'Receipt';

  @override
  String get coInvoiceNumber => 'Invoice';

  @override
  String get coPaidStatus => 'Paid';

  @override
  String get coPartialStatus => 'Partly paid';

  @override
  String get coUnpaidStatus => 'Unpaid';

  @override
  String get coShare => 'Share';

  @override
  String get coWhatsApp => 'Send on WhatsApp';

  @override
  String get coNewSale => 'New sale';

  @override
  String get coDone => 'Done';

  @override
  String get coPickEmpty => 'Nothing to pick.';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileRole => 'Role';

  @override
  String get profileBusinesses => 'My businesses';

  @override
  String get profileCurrent => 'Current';

  @override
  String get profileSwitchTitle => 'Switch business?';

  @override
  String profileSwitchMessage(String name) {
    return 'You will see the data of $name.';
  }

  @override
  String get profileSwitch => 'Switch';

  @override
  String get profileLogoutConfirm => 'Log out of this phone?';

  @override
  String get profileLoadFailed => 'Could not load your profile.';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifNone => 'No notifications';

  @override
  String get notifNoneMessage => 'You are all caught up.';

  @override
  String get notifMarkAll => 'Mark all as read';

  @override
  String get packagesTitle => 'Packages';

  @override
  String get packagesCurrent => 'Your plan';

  @override
  String get packagesMonthly => 'Monthly';

  @override
  String get packagesYearly => 'Yearly';

  @override
  String get packagesPerMonth => 'per month';

  @override
  String get packagesPerYear => 'per year';

  @override
  String get packagesPopular => 'Popular';

  @override
  String get packagesRequest => 'Request upgrade';

  @override
  String get packagesRequestSent => 'Request sent. We will contact you.';

  @override
  String get packagesNone => 'No plans available';

  @override
  String get packagesNotes => 'Note for us (optional)';

  @override
  String get settingsGeneral => 'General Settings';

  @override
  String get settingsGeneralSub =>
      'Salon profile, operating hours, currency, tax rates, and regional format.';

  @override
  String get settingsCategories => 'Category Settings';

  @override
  String get settingsCategoriesSub =>
      'Manage product categories and salon service categories, classifications, and active states.';

  @override
  String get settingsReferrals => 'Referrals & Rewards';

  @override
  String get settingsReferralsSub =>
      'Share your referral code, invite fellow salons, and earn free monthly subscriptions.';

  @override
  String get settingsSalonName => 'Salon Business Name';

  @override
  String get settingsAddress => 'Physical Address / Branch';

  @override
  String get settingsTaxRate => 'Default Service Tax (%)';

  @override
  String get settingsTaxNote =>
      'Saved, but POS Terminal does not add tax yet (same as the web).';

  @override
  String get settingsOpening => 'Standard Opening Time';

  @override
  String get settingsClosing => 'Standard Closing Time';

  @override
  String get categoriesService => 'Service categories';

  @override
  String get categoriesProduct => 'Product categories';

  @override
  String get categoriesExpense => 'Expense categories';

  @override
  String get categoryAdd => 'Add category';

  @override
  String get categoryEdit => 'Edit category';

  @override
  String get categoryLabel => 'Category name';

  @override
  String get categoryNoneYet => 'No categories yet';

  @override
  String get referralCode => 'Your referral code';

  @override
  String get coPickApptTitle => 'Open appointments';

  @override
  String get coNoOpenAppts => 'No appointments waiting for checkout.';

  @override
  String get coClearAppt => 'Remove appointment';

  @override
  String get settingsBusinessHours => 'Business hours';

  @override
  String get settingsClosed => 'Closed';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsTimeZone => 'Time zone';

  @override
  String get servicePopular => 'Popular';

  @override
  String customerVisitCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String get apptStatToday => 'Today';

  @override
  String get apptStatTotal => 'Total';

  @override
  String get apptStatUpcoming => 'Upcoming';

  @override
  String get apptStatCancelled => 'Cancelled';

  @override
  String get productStatTotal => 'Total products';

  @override
  String get productStatActive => 'Active';

  @override
  String get productStatLow => 'Low stock';

  @override
  String get productStatOut => 'Out of stock';

  @override
  String notifTabAll(String n) {
    return 'All ($n)';
  }

  @override
  String notifTabUnread(String n) {
    return 'Unread ($n)';
  }

  @override
  String get notifNoUnread => 'No unread notifications';

  @override
  String get settingsSharedWeb => 'Shared Web';

  @override
  String get settingsSharedWebSub =>
      'Public salon booking website, custom slug, brand theme, booking rules, and social SEO.';

  @override
  String get sharedWebPublished => 'Published';

  @override
  String get sharedWebDraft => 'Not published';

  @override
  String get sharedWebLinkCopied => 'Link copied';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get serverSlowWait => 'Server is slow, please wait…';

  @override
  String get sharedWebStoreLink => 'Public store link';

  @override
  String get sharedWebCopyLink => 'Copy link';

  @override
  String get sharedWebLinkDraftHint =>
      'This link works after you publish the page.';

  @override
  String get sharedWebPublish => 'Publish';

  @override
  String get sharedWebUnpublish => 'Unpublish';

  @override
  String get sharedWebShow => 'Show on the page';

  @override
  String get sharedWebShowPrices => 'Show prices';

  @override
  String get sharedWebOnlineBooking => 'Allow online booking';

  @override
  String get sharedWebNeedsApproval => 'Bookings need approval';

  @override
  String get sharedWebDescription => 'Description';

  @override
  String get coTabProducts => 'Retail Products';

  @override
  String get coTabServices => 'Extra Services';

  @override
  String get packagesSwitch => 'Switch to this plan';

  @override
  String get bioOfferTitle => 'Enable biometric login?';

  @override
  String get bioOfferMessage =>
      'Open the app with your fingerprint or face next time. Your password is never saved on this phone.';

  @override
  String get bioEnable => 'Enable';

  @override
  String get bioNotNow => 'Not now';

  @override
  String get bioSwitchTitle => 'Biometric login';

  @override
  String get bioSwitchSub => 'Unlock with fingerprint or face';

  @override
  String get bioReasonEnable => 'Confirm to turn on biometric login';

  @override
  String get bioReasonUnlock => 'Unlock Salora POS';

  @override
  String get unlockTitle => 'App locked';

  @override
  String get unlockSubtitle => 'Use your fingerprint or face to continue';

  @override
  String get unlockFailed => 'Could not verify. Try again.';

  @override
  String get unlockButton => 'Unlock';

  @override
  String get unlockUsePassword => 'Use password instead';

  @override
  String get coSharePdf => 'Share PDF';

  @override
  String get coCategoryAll => 'All';

  @override
  String get coCashFull => 'Cash Full';

  @override
  String get coCardFull => 'Card Full';

  @override
  String get errScreenTitle => 'This part could not be shown';

  @override
  String get errScreenBody => 'Something went wrong. Go back and try again.';

  @override
  String get limitStaff => 'Staff Limit';

  @override
  String get limitServices => 'Services';

  @override
  String get limitProducts => 'Products';

  @override
  String get planLockedTitle => 'Package upgrade needed';

  @override
  String get planLockedBody =>
      'Your current package does not include this feature.';

  @override
  String get planUpgradeButton => 'Upgrade Package';

  @override
  String get settingsStaff => 'Staff Settings';

  @override
  String get settingsStaffSub =>
      'Staff role permissions, POS checkout access, login policies, and shift rules.';

  @override
  String get settingsLayout => 'Layout Settings';

  @override
  String get settingsLayoutSub =>
      'POS receipt templates, invoice branding, compact views, and print layouts.';

  @override
  String get settingsNotifications => 'Notification Settings';

  @override
  String get settingsNotificationsSub =>
      'SMS reminders, automated booking confirmations, customer alerts, and email notifications.';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsSecuritySub =>
      'Biometric login and auto-lock time on this phone.';

  @override
  String get settingsResetDefaults => 'Reset Defaults';

  @override
  String get settingsResetConfirm =>
      'Reset these settings to the defaults? Your current values will be replaced.';

  @override
  String get layoutSave => 'Save Layout Settings';

  @override
  String get layoutTemplate => 'Invoice template';

  @override
  String get templateModern => 'Modern';

  @override
  String get templateThermal => 'Thermal';

  @override
  String get templateLuxury => 'Luxury';

  @override
  String get layoutCompact => 'Compact Table Rows';

  @override
  String get layoutShowLogo => 'Print Salon Logo on Top of Invoice';

  @override
  String get layoutShowStylist =>
      'Show Assigned Stylist Name on Customer Receipt';

  @override
  String get layoutShowDuration => 'Display Duration on Receipt Line Items';

  @override
  String get layoutHeader => 'Receipt Top Header Note';

  @override
  String get layoutFooter => 'Receipt Footer Disclaimer / Social Handles';

  @override
  String get nsSave => 'Save Notification Settings';

  @override
  String get nsInAppSection => 'In-app notifications';

  @override
  String get nsInAppAppointments => 'Appointments';

  @override
  String get nsInAppLowStock => 'Low stock';

  @override
  String get nsInAppPayments => 'Payments';

  @override
  String get nsCustomerSection => 'Customer messages';

  @override
  String get nsBookingSms => 'Send Booking Confirmation SMS';

  @override
  String get nsReminderSms => 'Send Appointment Reminder SMS';

  @override
  String get nsReminderTiming => 'Reminder Timing';

  @override
  String nsHoursBefore(int h) {
    return '$h hour(s) before';
  }

  @override
  String get nsWhatsapp => 'Enable WhatsApp Direct Share Links';

  @override
  String get nsEmailSection => 'Email';

  @override
  String get nsLowStockEmail => 'Low Stock Product Alert Emails';

  @override
  String get nsManagerEmail => 'Manager Notification Email';

  @override
  String get ssRoles => 'Staff Roles';

  @override
  String get ssMatrix => 'Permission Matrix';

  @override
  String get ssPolicies => 'Login & Shift Policies';

  @override
  String get roleAdd => 'Add Role';

  @override
  String get roleEdit => 'Edit Role';

  @override
  String get roleName => 'Role name';

  @override
  String get roleDescription => 'Description';

  @override
  String get roleDeleteConfirm =>
      'Delete this role? Staff using it may lose access.';

  @override
  String get roleNone => 'No roles yet';

  @override
  String get roleBuiltIn => 'Built-in';

  @override
  String get ssPickRole => 'Select a role';

  @override
  String get ssSelectAll => 'Select all';

  @override
  String get ssDeselectAll => 'Deselect all';

  @override
  String get ssSavePermissions => 'Save permissions';

  @override
  String get pgAppointments => 'Appointments';

  @override
  String get pgPos => 'POS & Checkout';

  @override
  String get pgInventory => 'Inventory & Services';

  @override
  String get pgCustomers => 'Customers & Financials';

  @override
  String get permViewAppointments => 'View appointments';

  @override
  String get permCreateAppointments => 'Create appointments';

  @override
  String get permEditCancelAppointments => 'Edit / cancel appointments';

  @override
  String get permCheckoutAppointments => 'Check out appointments';

  @override
  String get permAccessPosCheckout => 'Access POS checkout';

  @override
  String get permApplyDiscounts => 'Apply discounts';

  @override
  String get permProcessRefunds => 'Process refunds';

  @override
  String get permReprintReceipts => 'Reprint receipts';

  @override
  String get permViewProducts => 'View products';

  @override
  String get permManageInventory => 'Manage inventory';

  @override
  String get permManageServices => 'Manage services';

  @override
  String get permViewCustomers => 'View customers';

  @override
  String get permManageCustomers => 'Manage customers';

  @override
  String get permViewFinancialLedger => 'View financial ledger';

  @override
  String get permManageStaff => 'Manage staff & settings';

  @override
  String get ssPoliciesLocalNote =>
      'These policies are saved on this phone only. They are not enforced yet.';

  @override
  String get ssPoliciesHint =>
      'Same as the web: these are reminders for your team.';

  @override
  String get polRequirePin => 'Require Staff PIN for Checkout Transactions';

  @override
  String get polAutoLogout => 'Auto-logout after idle (minutes)';

  @override
  String get polWorkingHours => 'Restrict login to working hours';

  @override
  String get polOwnBookings => 'Staff can only view own bookings';

  @override
  String get polAutoAssign => 'Auto-assign walk-ins';

  @override
  String get polEnforceBreaks => 'Enforce break schedule';

  @override
  String get polBreakMinutes => 'Mandatory break duration (minutes)';

  @override
  String get polSave => 'Save Staff Policies';

  @override
  String get secIdleTitle => 'Auto-lock after idle';

  @override
  String secMinutes(int m) {
    return '$m minutes';
  }

  @override
  String get secIdleHint =>
      'With biometric login on the app locks; otherwise you are signed out.';

  @override
  String get logoUpload => 'Upload logo';

  @override
  String get logoRemove => 'Remove logo';

  @override
  String get logoRemoveConfirm => 'Remove the salon logo?';

  @override
  String get logoInvalid => 'Use a PNG, JPG, WEBP or GIF image up to 5 MB.';

  @override
  String get notifClearAll => 'Clear all';

  @override
  String get notifClearConfirm => 'Remove all notifications?';

  @override
  String get notifView => 'View';

  @override
  String get platformMaintenance => 'Scheduled maintenance is in progress.';

  @override
  String get shareCatalog => 'Share';

  @override
  String get shareCopied => 'Link copied';

  @override
  String get shareNoSlug => 'Set up Shared Web in Settings first.';

  @override
  String get commonView => 'View';

  @override
  String get coWalkInTitle => 'Walk-in Customer';

  @override
  String get coWalkInBody => 'New sale without an appointment.';

  @override
  String get coLoadAppointment => 'Load Appointment';

  @override
  String get coApptLoaded => 'Appointment loaded';

  @override
  String get coSearchProducts => 'Search products or SKU';

  @override
  String get coSearchServices => 'Search services';

  @override
  String coSku(Object sku) {
    return 'SKU: $sku';
  }

  @override
  String get coAddToCart => '+ Add';

  @override
  String get coShowMore => 'Show more';

  @override
  String get coCart => 'Cart';

  @override
  String get coCartEmpty =>
      'The cart is empty. Add products or services above.';

  @override
  String get coCustomerDetails => 'Customer Details';

  @override
  String get coClientName => 'Client name (optional)';

  @override
  String get coWhatsAppPhone => 'Phone (for WhatsApp receipt)';

  @override
  String get coBillingBreakdown => 'Billing Breakdown';

  @override
  String get coPayments => 'Payments';

  @override
  String get coPaymentMethod => 'Payment method';

  @override
  String get coTotalPaid => 'Total paid';

  @override
  String get coResetPos => 'Reset POS';

  @override
  String get coResetConfirm => 'Clear the cart and start a new sale?';

  @override
  String get coNoProductsInCategory =>
      'No retail products available in this category.';

  @override
  String coNoServicesMatch(Object q) {
    return 'No services found matching \"$q\".';
  }

  @override
  String coNoProductsMatch(Object q) {
    return 'No retail products found matching \"$q\".';
  }

  @override
  String coAdded(Object name) {
    return 'Added: $name';
  }

  @override
  String get coMethodCash => 'Cash';

  @override
  String get coMethodCard => 'Credit/Debit Card';

  @override
  String get coMethodBank => 'Bank Transfer';

  @override
  String get coMethodDigital => 'Digital/QR';

  @override
  String get gsTabProfile => 'Salon Profile';

  @override
  String get gsTabFinancial => 'Financial & Regional';

  @override
  String get gsTabOperations => 'Daily Operations';

  @override
  String get gsPhone => 'Official Phone Number';

  @override
  String get gsEmail => 'Contact Email';

  @override
  String get settingsSaved => 'Settings Saved!';

  @override
  String get gsLogo => 'Salon Logo';

  @override
  String get logoHint => 'PNG, JPG, WEBP or GIF, max 5 MB.';

  @override
  String get logoUploaded => 'Logo uploaded';

  @override
  String get logoRemoved => 'Logo removed';

  @override
  String get gsLanguageNote => 'Also changes the app language on this phone.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsAppOnly => 'This phone';

  @override
  String get commonFixErrors => 'Please fix the marked fields.';

  @override
  String get catTabProduct => 'Product';

  @override
  String get catTabService => 'Service';

  @override
  String get catTabExpense => 'Expense';

  @override
  String categoryItems(Object n) {
    return '$n items';
  }

  @override
  String get refShareTitle => 'Share Your Code';

  @override
  String get refCopy => 'Copy Code';

  @override
  String get refCopied => 'Code copied';

  @override
  String get refWhatsApp => 'Invite via WhatsApp';

  @override
  String refInviteText(Object code, Object link) {
    return 'Join Salora, the salon POS I use. Register with my referral code $code and we both get rewarded. $link';
  }

  @override
  String get refTotal => 'Total Referrals';

  @override
  String get refSuccessful => 'Successful Activations';

  @override
  String get refRewards => 'Rewards Earned';

  @override
  String get refHowTitle => 'How the Referral Program Works';

  @override
  String get refStep1 => 'Share Your Code';

  @override
  String get refStep1Body => 'Send your referral code to other salon owners.';

  @override
  String get refStep2 => 'They Register';

  @override
  String get refStep2Body => 'They sign up for Salora using your code.';

  @override
  String get refStep3 => 'Both Get Rewarded';

  @override
  String get refStep3Body =>
      'When their account is activated, you both earn free subscription time.';

  @override
  String get refHistory => 'Referred Salons History';

  @override
  String get refNoneYet => 'No Referrals Yet';

  @override
  String get sharedWebSeoTitle => 'SEO title';

  @override
  String get sharedWebSeoDesc => 'SEO description';

  @override
  String errorServer(Object code) {
    return 'The server had a problem (error $code). Please try again later.';
  }

  @override
  String roleStaffCount(Object n) {
    return '$n staff';
  }

  @override
  String get loginForbidden =>
      'Your account does not have permission to access the portal. Please contact your salon owner.';

  @override
  String get sessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get bioNotSetUp =>
      'No fingerprint or face is set up on this phone. Add one in the phone\'s Settings to use biometric login.';

  @override
  String get navDashboardShort => 'Dashboard';

  @override
  String get navAppointmentsShort => 'Appt';

  @override
  String get navPosShort => 'POS';

  @override
  String get navProductsShort => 'Products';

  @override
  String get resetTitle => 'Reset password';

  @override
  String resetStep(Object n) {
    return 'Step $n of 3';
  }

  @override
  String get resetEmailHint =>
      'Enter your account e-mail. We will send a 6-digit code.';

  @override
  String resetCodeHint(Object email) {
    return 'Enter the 6-digit code sent to $email.';
  }

  @override
  String get resetCode => '6-digit code';

  @override
  String get resetCodeInvalid => 'Enter the 6 digits.';

  @override
  String get resetResend => 'Resend code';

  @override
  String resetResendIn(Object s) {
    return 'Resend in ${s}s';
  }

  @override
  String get resetResent => 'A new code was sent.';

  @override
  String get resetNewPassword => 'New password';

  @override
  String get resetConfirmPassword => 'Confirm new password';

  @override
  String get resetPasswordMismatch => 'The passwords do not match.';

  @override
  String get resetContinue => 'Continue';

  @override
  String get resetSave => 'Save new password';

  @override
  String get resetDone => 'Password changed. Sign in with the new password.';

  @override
  String get errorTimeout =>
      'The server is slow to answer. Please try again in a moment.';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get registerTitle => 'Create a salon account';

  @override
  String get registerStepOwner => 'Owner Details';

  @override
  String get registerStepOtp => 'OTP Verification';

  @override
  String get registerStepSalon => 'Salon Details';

  @override
  String get registerStepDone => 'Complete';

  @override
  String registerStepOf(Object n, Object name) {
    return 'Step $n of 4: $name';
  }

  @override
  String get registerOwnerTitle => 'Owner Details';

  @override
  String get registerOwnerSubtitle =>
      'Please enter your owner details to register your salon';

  @override
  String get registerFullName => 'Full Name';

  @override
  String get registerFullNameHint => 'e.g. Kasun Perera';

  @override
  String get registerFullNameError => 'Please enter your full name.';

  @override
  String get registerEmail => 'Email Address';

  @override
  String get registerMobile => 'Mobile Phone';

  @override
  String get registerConfirmPassword => 'Confirm Password';

  @override
  String get registerReferral => 'Referral Code';

  @override
  String get registerReferralHint => 'e.g. GLAM-7X9K2';

  @override
  String get registerReferralChecking => 'Checking code…';

  @override
  String registerReferredBy(Object name) {
    return 'Referred by $name';
  }

  @override
  String get registerPartnerSalon => 'Partner Salon';

  @override
  String get registerReferralBonus => 'Bonus Applied';

  @override
  String get registerReferralNotFound =>
      'Referral code not found. You can proceed without one.';

  @override
  String get registerTerms =>
      'I agree to the Terms of Service & Privacy Policy.';

  @override
  String get registerTermsError => 'Please agree to the Terms of Service.';

  @override
  String get registerContinueVerify => 'Continue to Verification';

  @override
  String get registerSendingCode => 'Sending Code...';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get registerSignIn => 'Sign In';

  @override
  String get registerOtpTitle => 'OTP Verification';

  @override
  String get registerOtpSubtitle =>
      'Enter the 6-digit code sent to verify your identity';

  @override
  String get registerYourEmail => 'your email';

  @override
  String get registerYourPhone => 'your phone';

  @override
  String get registerOtpLabel => 'Verification Code';

  @override
  String get registerVerify => 'Verify & Continue';

  @override
  String get registerVerifying => 'Verifying...';

  @override
  String get registerEditDetails => 'Edit details';

  @override
  String get registerResend => 'Resend Code';

  @override
  String get registerSalonTitle => 'Salon Details';

  @override
  String get registerSalonSubtitle =>
      'Set up your salon location and basic details';

  @override
  String get registerSalonName => 'Salon Name';

  @override
  String get registerSalonNameHint => 'e.g. Glamour Hair & Beauty Lounge';

  @override
  String get registerSalonNameError => 'Please enter your salon name.';

  @override
  String get registerSlug => 'Public link name';

  @override
  String get registerSlugChecking => 'Checking link name…';

  @override
  String get registerSlugFree => 'This link name is available.';

  @override
  String get registerSlugTaken =>
      'This link name is already taken. Try another.';

  @override
  String get registerAddress => 'Street Address';

  @override
  String get registerAddressHint => 'e.g. 45 Galle Road, Bambalapitiya';

  @override
  String get registerAddressError =>
      'Please enter the salon\'s street address.';

  @override
  String get registerCity => 'City / Town';

  @override
  String get registerCityError => 'Please enter your city/town.';

  @override
  String get registerDistrict => 'District';

  @override
  String get registerSalonPhone => 'Salon Phone';

  @override
  String get registerSalonEmail => 'Salon Email';

  @override
  String get registerComplete => 'Complete Registration';

  @override
  String get registerCreating => 'Creating Salon Workspace...';

  @override
  String get registerBack => 'Back';

  @override
  String get registerDoneTitle => 'Registration Completed Successfully';

  @override
  String registerDoneSubtitle(Object salon) {
    return '$salon is ready to take bookings and sales.';
  }

  @override
  String get registerAdmin => 'Admin';

  @override
  String get registerShareEarn => 'Share & Earn Free SaaS Months';

  @override
  String get registerYourReferral => 'Your Referral Code';

  @override
  String get registerLaunch => 'Launch POS Dashboard';

  @override
  String get registerDiscardTitle => 'Discard registration?';

  @override
  String get registerDiscardMessage => 'The details you typed will be lost.';

  @override
  String get registerDiscard => 'Discard';

  @override
  String get phoneHint => 'e.g. 0711415147 or 711415147';

  @override
  String get phoneRequired => 'Phone number is required.';

  @override
  String get phoneInvalid =>
      'Enter a valid Sri Lankan number (e.g. 0711415147 or 711415147).';

  @override
  String get navWebOrders => 'Web Orders';

  @override
  String get orderAll => 'All Orders';

  @override
  String get orderPending => 'Pending';

  @override
  String get orderReady => 'Ready for Pickup';

  @override
  String get orderCompleted => 'Completed';

  @override
  String get orderCancelled => 'Cancelled';

  @override
  String get orderStatTotal => 'Total Orders';

  @override
  String get orderSearch => 'Search web orders...';

  @override
  String get orderNone => 'No web orders found';

  @override
  String get orderNoneMessage =>
      'Product orders placed by customers on your Share Web store will appear here.';

  @override
  String orderItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get orderMarkReady => 'Mark Ready';

  @override
  String get orderMarkReadyFull => 'Mark Ready for Pickup';

  @override
  String get orderProceedCheckout => 'Proceed to Checkout';

  @override
  String get orderPrintBill => 'Print Bill';

  @override
  String get orderPrintShare => 'Print / Share Bill';

  @override
  String get orderCancel => 'Cancel order';

  @override
  String orderCancelTitle(Object number) {
    return 'Cancel order #$number?';
  }

  @override
  String get orderCancelMessage =>
      'The customer\'s order will be marked as Cancelled.';

  @override
  String orderMarkedAs(Object number, Object status) {
    return 'Order $number marked as $status.';
  }

  @override
  String orderTitle(Object number) {
    return 'Order #$number';
  }

  @override
  String get orderCustomer => 'Customer';

  @override
  String get orderTotalAmount => 'Total Amount';

  @override
  String get orderPickupTitle => 'Web Order Pickup';

  @override
  String orderItemsLoaded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items loaded into cart',
      one: '1 item loaded into cart',
    );
    return '$_temp0';
  }

  @override
  String get orderSwitchWalkIn => 'Switch to Walk-in Sale';

  @override
  String orderAlreadyDone(Object number) {
    return 'Web Order #$number has already been checked out and completed.';
  }

  @override
  String orderWasCancelled(Object number) {
    return 'Web Order #$number was cancelled and cannot be checked out.';
  }

  @override
  String get notesTitle => 'Treatment / Allergy Notes';

  @override
  String get notesHint =>
      'e.g. Mild redness with hair dye, allergic to fragrance, use sensitive formula next visit...';

  @override
  String get notesPresetAllergy => 'Allergy reaction noted';

  @override
  String get notesPresetSensitive => 'Sensitive scalp / skin';

  @override
  String get notesPresetAmmoniaFree => 'Use ammonia-free formula';

  @override
  String get notesPresetPatchTest => 'Patch test required next visit';

  @override
  String apptScheduledRefuse(Object date) {
    return 'This appointment is scheduled for $date. Please reschedule it to today before checking out.';
  }

  @override
  String apptScheduledOn(Object date) {
    return 'Scheduled ($date)';
  }

  @override
  String get calList => 'List';

  @override
  String get calCalendar => 'Calendar';

  @override
  String get calPrevMonth => 'Previous month';

  @override
  String get calNextMonth => 'Next month';

  @override
  String get calToday => 'Today';

  @override
  String calMonthTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appointments this month',
      one: '1 appointment this month',
      zero: 'No appointments this month',
    );
    return '$_temp0';
  }

  @override
  String calCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appointments',
      one: '1 appointment',
      zero: 'no appointments',
    );
    return '$_temp0';
  }

  @override
  String get calNoAppointments => 'No appointments on this day.';

  @override
  String get searchBy => 'Search by';

  @override
  String get searchFieldAll => 'All Fields';

  @override
  String get searchFieldOrderId => 'Order ID';

  @override
  String get searchFieldClient => 'Client Name';

  @override
  String get searchFieldService => 'Service';

  @override
  String get searchFieldSpecialist => 'Specialist';

  @override
  String get apptPrint => 'Print / Share Bill';

  @override
  String get customerSortRecent => 'Recent';

  @override
  String get customerSortVisits => 'Visits';

  @override
  String get customerSortSpent => 'Spent';

  @override
  String get customerSortName => 'Name';

  @override
  String get commonSortBy => 'Sort by';

  @override
  String customerAlso(Object names) {
    return 'Also: $names';
  }

  @override
  String get customerAlsoKnownAs => 'Also saved as';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search appointments, customers, orders…';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchQuickPages => 'Quick pages';

  @override
  String get searchMinChars => 'Type at least 2 characters to search.';

  @override
  String searchNoResults(Object query) {
    return 'No results for \"$query\".';
  }

  @override
  String get dashLowStockTitle => 'Low stock alert';

  @override
  String dashLowStockBody(Object low, Object out) {
    return '$low low · $out out of stock. Tap to restock.';
  }

  @override
  String apptConflict(String staff, String time, String number) {
    return '$staff already has a booking at $time ($number). Choose another time or staff member.';
  }

  @override
  String loginLockedMinutes(String time) {
    return 'Too many attempts. Try again in $time minutes.';
  }

  @override
  String loginLockedSeconds(String seconds) {
    return 'Too many attempts. Try again in $seconds seconds.';
  }

  @override
  String get accountDeleteButton => 'Delete my account';

  @override
  String get accountDeleteTitle => 'Delete your account?';

  @override
  String get accountDeleteMessage =>
      'This permanently deletes your Salora POS login. You will be logged out and cannot log in again with this account. Enter your password to confirm.';

  @override
  String get accountDeleteConfirm => 'Delete account';

  @override
  String get accountDeletePasswordRequired => 'Enter your password';

  @override
  String get accountDeleteUnavailable =>
      'Account deletion is not available on the server yet. Please try again later.';

  @override
  String get accountDeleteFailed =>
      'Could not delete the account. Check your password and internet, then try again.';

  @override
  String get accountDeleteDone => 'Your account was deleted';

  @override
  String get rootWarningTitle => 'Rooted phone';

  @override
  String get rootWarningMessage =>
      'This phone is rooted. Your salon data may be less safe. The app will keep working.';

  @override
  String get rootWarningOk => 'I understand';

  @override
  String get busyPleaseWait => 'Payment in progress. Please wait.';

  @override
  String get coQtyLess => 'One less';

  @override
  String get coQtyMore => 'One more';

  @override
  String get coQtyRemove => 'Remove from cart';

  @override
  String get coOfflineSaleNote =>
      'No internet. This bill will be saved on the phone and sent automatically when the internet is back.';

  @override
  String coOfflineReceiptNote(String number) {
    return 'Offline bill $number. It is sent to the server automatically when the internet is back.';
  }

  @override
  String get syncTitle => 'Offline bills';

  @override
  String syncButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offline bills',
      one: '1 offline bill',
    );
    return '$_temp0';
  }

  @override
  String syncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills are waiting to be sent.',
      one: '1 bill is waiting to be sent.',
      zero: 'Nothing is waiting.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRunning => 'Sending…';

  @override
  String get syncNeedsInternet => 'Connect to the internet to send them.';

  @override
  String get syncProblems => 'Problems';

  @override
  String get syncNoProblems =>
      'No problems. Every bill reached the server or is waiting to be sent.';

  @override
  String get syncStatusFailed => 'Not accepted';

  @override
  String get syncStatusCheck => 'Check needed';

  @override
  String get syncStatusWarning => 'Synced with a note';

  @override
  String get syncCheckHelp =>
      'The server did not answer in time. Look for this bill in the web app. If it is there, tap \"It is on the server\". If not, tap \"Send again\".';

  @override
  String get syncWarnStock =>
      'Stock went below zero for a product in this bill. Please count the stock.';

  @override
  String get syncWarnPrice =>
      'The server total is different from what the customer paid (a price changed while offline).';

  @override
  String get syncSendAgain => 'Send again';

  @override
  String get syncOnServer => 'It is on the server';

  @override
  String get syncViewBill => 'View bill';

  @override
  String get syncOk => 'OK';

  @override
  String get syncDelete => 'Delete';

  @override
  String get syncDeleteTitle => 'Delete this offline bill?';

  @override
  String syncDeleteMessage(String number) {
    return 'The server never accepted bill $number. It is removed from this phone for ever.';
  }

  @override
  String syncServerNumber(String number) {
    return 'Server number: $number';
  }

  @override
  String get logoutUnsyncedTitle => 'Bills not sent yet';

  @override
  String logoutUnsyncedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offline bills are not on the server yet.',
      one: '1 offline bill is not on the server yet.',
    );
    return '$_temp0 They stay on this phone and are sent when you log in again.';
  }

  @override
  String get logoutUnsyncedStaff => 'Please sync first, or ask the owner.';

  @override
  String get logoutAnyway => 'Log out anyway';

  @override
  String get offlineCannotDo => 'No internet, so this cannot be done now.';

  @override
  String get customerSavedOffline =>
      'Saved on the phone. The customer is sent to the server when the internet is back.';

  @override
  String get refundButton => 'Refund';

  @override
  String refundTitle(String number) {
    return 'Refund $number';
  }

  @override
  String get refundItems => 'What goes back?';

  @override
  String get refundReason => 'Reason';

  @override
  String get refundReasonWrong => 'Wrong item';

  @override
  String get refundReasonUnhappy => 'Customer unhappy';

  @override
  String get refundReasonNotDone => 'Service not done';

  @override
  String get refundReasonOther => 'Other';

  @override
  String get refundReasonHint => 'Write the reason';

  @override
  String get refundMethod => 'Pay back by';

  @override
  String get refundAmount => 'Refund amount';

  @override
  String refundLeft(String amount) {
    return 'Can still be refunded: $amount';
  }

  @override
  String refundConfirm(String amount) {
    return 'Refund $amount? This cannot be undone.';
  }

  @override
  String get refundDone => 'Refund saved';

  @override
  String get refundTooOld =>
      'Refunds are possible only within 7 days of the bill.';

  @override
  String get refundTooMuch => 'That is more than what can still be refunded.';

  @override
  String get refundNothing => 'Choose at least one item to refund.';

  @override
  String get refundReasonMissing => 'Please write the reason.';

  @override
  String get refundReceiptTitle => 'REFUND';

  @override
  String refundOriginal(String number) {
    return 'Original bill $number';
  }

  @override
  String refundBy(String name) {
    return 'By $name';
  }

  @override
  String get refundHistory => 'Refunds';

  @override
  String get syncOnServerTitle => 'Is this bill really on the server?';

  @override
  String syncOnServerMessage(String number, String amount, String time) {
    return 'Only tap Yes if you found bill $number ($amount, $time) in the web app. It will NOT be sent again.';
  }

  @override
  String get syncYesOnServer => 'Yes, it is there';

  @override
  String get printerTitle => 'Printer';

  @override
  String get printerSub => 'Bluetooth receipt printer (58 / 80 mm)';

  @override
  String get printerNone => 'No printer chosen';

  @override
  String get printerChoose => 'Paired printers';

  @override
  String get printerPairHelp =>
      'Pair the printer first in the phone\'s Bluetooth settings, then tap Refresh.';

  @override
  String get printerNoPaired => 'No paired Bluetooth devices found.';

  @override
  String get printerRefresh => 'Refresh';

  @override
  String get printerPaper => 'Paper width';

  @override
  String get printer58 => '58 mm (small)';

  @override
  String get printer80 => '80 mm (wide)';

  @override
  String get printerAutoPrint => 'Print after every sale';

  @override
  String get printerCopies => 'Copies';

  @override
  String get printerAlwaysImage => 'Always print as a picture';

  @override
  String get printerAlwaysImageSub =>
      'Turn on if English letters print wrong. Sinhala and Tamil always print as a picture.';

  @override
  String get printerTest => 'Test print';

  @override
  String get printerPreview => 'Preview';

  @override
  String get printerTestText =>
      'Test print. If you can read this, the printer works.';

  @override
  String get printerPreviewTitle => 'Print preview';

  @override
  String get printPrint => 'Print';

  @override
  String get printDone => 'Sent to the printer';

  @override
  String get printErrNoPrinter =>
      'No printer chosen. Choose one in Settings > Printer.';

  @override
  String get printErrPermission =>
      'Allow \"Nearby devices\" for Salora POS to print.';

  @override
  String get printErrBluetoothOff => 'Turn on Bluetooth to print.';

  @override
  String get printErrConnect =>
      'Could not reach the printer. Is it on and close by?';

  @override
  String get printErrWrite => 'Printing stopped. Try again.';

  @override
  String get printRetry => 'Retry';

  @override
  String get pushAskTitle => 'Get alerts?';

  @override
  String get pushAskMessage =>
      'Salora POS can tell you about new appointments, new web orders and low stock, even when the app is closed. You can turn this off any time in the phone settings.';

  @override
  String get pushAskAllow => 'Allow alerts';

  @override
  String get pushAskLater => 'Not now';

  @override
  String get pushChannelAppointments => 'Appointments';

  @override
  String get pushChannelOrders => 'Web orders';

  @override
  String get pushChannelStock => 'Low stock';

  @override
  String get devTestCrash => 'DEV: test crash report';

  @override
  String get devFirebaseOff =>
      'Firebase is not set up in this build (no google-services.json).';
}
