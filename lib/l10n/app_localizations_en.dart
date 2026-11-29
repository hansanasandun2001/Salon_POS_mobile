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
  String get emptyList => 'Nothing here yet';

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
  String get navAppointments => 'Bookings';

  @override
  String get navCheckout => 'Checkout';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navMore => 'More';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get logout => 'Log out';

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
  String get loginShow => 'Show';

  @override
  String get loginHide => 'Hide';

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
  String get languagePickerSubtitle =>
      'You can change this later on the login screen.';

  @override
  String get dashToday => 'Today';

  @override
  String get dashThisWeek => 'This week';

  @override
  String get dashThisMonth => 'This month';

  @override
  String get dashRevenue => 'Revenue';

  @override
  String get dashRevenueCaption => 'From completed sales';

  @override
  String get dashPayments => 'Payments received';

  @override
  String get dashAppointments => 'Bookings';

  @override
  String get dashCancelled => 'Cancelled';

  @override
  String get dashBookingRate => 'Booking rate';

  @override
  String get dashCustomers => 'Customers';

  @override
  String get dashSoldProducts => 'Products sold';

  @override
  String get dashOrdersChart => 'Service orders';

  @override
  String get dashTopServices => 'Top services';

  @override
  String get dashTopProducts => 'Top products';

  @override
  String get dashPaymentTypes => 'Payment types';

  @override
  String get dashEmptyTitle => 'No activity yet';

  @override
  String get dashEmptyMessage =>
      'Sales and bookings for this period will show here.';

  @override
  String get dashNoAccessTitle => 'Nothing to show';

  @override
  String get dashNoAccessMessage =>
      'Your account cannot see dashboard numbers. Ask the owner.';

  @override
  String get dashProductOrdersChart => 'Product orders';

  @override
  String get dashChoosePeriod => 'Choose period';

  @override
  String get dashSectionEmpty => 'No data for this period';

  @override
  String get dashSectionError => 'Could not load this section';

  @override
  String get dashThisYear => 'This year';

  @override
  String get dashLast7Days => 'Last 7 days';

  @override
  String get dashLast30Days => 'Last 30 days';

  @override
  String get comingSoonMessage =>
      'We are building this screen. It will arrive in an update soon.';
}
