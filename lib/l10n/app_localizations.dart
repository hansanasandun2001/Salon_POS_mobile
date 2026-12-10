import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Salora POS'**
  String get appName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSinhala.
  ///
  /// In en, this message translates to:
  /// **'සිංහල'**
  String get languageSinhala;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineMessage;

  /// No description provided for @pendingBills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill waiting to sync} other{{count} bills waiting to sync}}'**
  String pendingBills(int count);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errorNetwork;

  /// No description provided for @noAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get noAccessTitle;

  /// No description provided for @noAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to open this page. Ask the owner.'**
  String get noAccessMessage;

  /// No description provided for @posSalon.
  ///
  /// In en, this message translates to:
  /// **'Salon'**
  String get posSalon;

  /// No description provided for @posRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail shop'**
  String get posRetail;

  /// No description provided for @posRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get posRestaurant;

  /// No description provided for @posUnknown.
  ///
  /// In en, this message translates to:
  /// **'Other business'**
  String get posUnknown;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// No description provided for @navCheckout.
  ///
  /// In en, this message translates to:
  /// **'POS Terminal'**
  String get navCheckout;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get profileBusiness;

  /// No description provided for @loginEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get loginFieldRequired;

  /// No description provided for @fieldEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get fieldEmailInvalid;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get loginInvalidCredentials;

  /// No description provided for @loginOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please try again.'**
  String get loginOffline;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Please try again.'**
  String get loginFailed;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your salon workspace.'**
  String get loginSubtitle;

  /// No description provided for @loginForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgot;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a salon account'**
  String get loginCreateAccount;

  /// No description provided for @loginServerError.
  ///
  /// In en, this message translates to:
  /// **'Server problem. Please try again later.'**
  String get loginServerError;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'Salon point of sale'**
  String get brandTagline;

  /// No description provided for @languagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languagePickerTitle;

  /// No description provided for @languagePickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get languagePickerSubtitle;

  /// No description provided for @dashToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashToday;

  /// No description provided for @dashThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get dashThisWeek;

  /// No description provided for @dashThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get dashThisMonth;

  /// No description provided for @dashRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenues'**
  String get dashRevenue;

  /// No description provided for @dashAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get dashAppointments;

  /// No description provided for @dashCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get dashCustomers;

  /// No description provided for @dashSoldProducts.
  ///
  /// In en, this message translates to:
  /// **'Sold Products'**
  String get dashSoldProducts;

  /// No description provided for @dashOrdersChart.
  ///
  /// In en, this message translates to:
  /// **'Orders Based on Services'**
  String get dashOrdersChart;

  /// No description provided for @dashTopServices.
  ///
  /// In en, this message translates to:
  /// **'Top Services'**
  String get dashTopServices;

  /// No description provided for @dashTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Products'**
  String get dashTopProducts;

  /// No description provided for @dashPaymentTypes.
  ///
  /// In en, this message translates to:
  /// **'Payment Types'**
  String get dashPaymentTypes;

  /// No description provided for @dashNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get dashNoAccessTitle;

  /// No description provided for @dashNoAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account cannot see dashboard numbers. Ask the owner.'**
  String get dashNoAccessMessage;

  /// No description provided for @dashProductOrdersChart.
  ///
  /// In en, this message translates to:
  /// **'Orders Based on Products'**
  String get dashProductOrdersChart;

  /// No description provided for @dashChoosePeriod.
  ///
  /// In en, this message translates to:
  /// **'Choose period'**
  String get dashChoosePeriod;

  /// No description provided for @dashSectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No data for this period'**
  String get dashSectionEmpty;

  /// No description provided for @dashSectionError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this section'**
  String get dashSectionError;

  /// No description provided for @dashThisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get dashThisYear;

  /// No description provided for @dashLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get dashLast7Days;

  /// No description provided for @dashLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 Days'**
  String get dashLast30Days;

  /// No description provided for @comingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'We are building this screen. It will arrive in an update soon.'**
  String get comingSoonMessage;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get navLedger;

  /// No description provided for @navIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get navIncome;

  /// No description provided for @navExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get navExpenses;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navPackages.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get navPackages;

  /// No description provided for @navPosTerminal.
  ///
  /// In en, this message translates to:
  /// **'POS Terminal'**
  String get navPosTerminal;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @dashSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get dashSummary;

  /// No description provided for @dashTotalBookings.
  ///
  /// In en, this message translates to:
  /// **'Total: {count, plural, =1{1 booking} other{{count} bookings}}'**
  String dashTotalBookings(int count);

  /// No description provided for @dashTotalSales.
  ///
  /// In en, this message translates to:
  /// **'Total: {count, plural, =1{1 sale} other{{count} sales}}'**
  String dashTotalSales(int count);

  /// No description provided for @dashChangeNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get dashChangeNew;

  /// No description provided for @dashVsYesterday.
  ///
  /// In en, this message translates to:
  /// **'vs yesterday'**
  String get dashVsYesterday;

  /// No description provided for @dashVsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'vs last week'**
  String get dashVsLastWeek;

  /// No description provided for @dashVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last month'**
  String get dashVsLastMonth;

  /// No description provided for @dashVsLastYear.
  ///
  /// In en, this message translates to:
  /// **'vs last year'**
  String get dashVsLastYear;

  /// No description provided for @dashVsPrev7Days.
  ///
  /// In en, this message translates to:
  /// **'vs previous 7 days'**
  String get dashVsPrev7Days;

  /// No description provided for @dashVsPrev30Days.
  ///
  /// In en, this message translates to:
  /// **'vs previous 30 days'**
  String get dashVsPrev30Days;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// No description provided for @commonDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get commonDeleted;

  /// No description provided for @commonActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get commonActive;

  /// No description provided for @commonInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get commonInactive;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commonName;

  /// No description provided for @commonPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get commonPhone;

  /// No description provided for @commonEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// No description provided for @commonNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get commonNotes;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get commonTime;

  /// No description provided for @commonAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commonAmount;

  /// No description provided for @commonCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get commonCategory;

  /// No description provided for @commonDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get commonRequired;

  /// No description provided for @commonInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get commonInvalidNumber;

  /// No description provided for @commonInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get commonInvalidPhone;

  /// No description provided for @commonNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get commonNoResults;

  /// No description provided for @commonNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or filter.'**
  String get commonNoResultsMessage;

  /// No description provided for @commonLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more. Tap to retry.'**
  String get commonLoadMoreFailed;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this.'**
  String get errorForbidden;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get confirmDeleteMessage;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @customerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get customerAdd;

  /// No description provided for @customerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get customerEdit;

  /// No description provided for @customerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get customerSearch;

  /// No description provided for @customerGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get customerGender;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @genderPreferNot.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderPreferNot;

  /// No description provided for @customerVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get customerVisits;

  /// No description provided for @customerSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get customerSpent;

  /// No description provided for @customerLastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit'**
  String get customerLastVisit;

  /// No description provided for @customerHistory.
  ///
  /// In en, this message translates to:
  /// **'Visit history'**
  String get customerHistory;

  /// No description provided for @customerNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No visits yet'**
  String get customerNoHistory;

  /// No description provided for @customerNone.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get customerNone;

  /// No description provided for @customerNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to create the first customer.'**
  String get customerNoneMessage;

  /// No description provided for @customerStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customerStatTotal;

  /// No description provided for @customerStatVisits.
  ///
  /// In en, this message translates to:
  /// **'Total visits'**
  String get customerStatVisits;

  /// No description provided for @customerStatRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get customerStatRevenue;

  /// No description provided for @customerStatAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg. spend'**
  String get customerStatAvg;

  /// No description provided for @customerDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this customer record? This cannot be undone.'**
  String get customerDeleteMessage;

  /// No description provided for @serviceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get serviceAdd;

  /// No description provided for @serviceEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get serviceEdit;

  /// No description provided for @serviceSearch.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get serviceSearch;

  /// No description provided for @serviceDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get serviceDuration;

  /// No description provided for @servicePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get servicePrice;

  /// No description provided for @serviceNone.
  ///
  /// In en, this message translates to:
  /// **'No services yet'**
  String get serviceNone;

  /// No description provided for @serviceNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to create your first service.'**
  String get serviceNoneMessage;

  /// No description provided for @serviceDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this service? Past appointments keep their records.'**
  String get serviceDeleteMessage;

  /// No description provided for @serviceMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String serviceMinutes(String n);

  /// No description provided for @serviceStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total services'**
  String get serviceStatTotal;

  /// No description provided for @serviceStatCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get serviceStatCategories;

  /// No description provided for @categoryNone.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get categoryNone;

  /// No description provided for @staffAdd.
  ///
  /// In en, this message translates to:
  /// **'Add staff'**
  String get staffAdd;

  /// No description provided for @staffEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit staff'**
  String get staffEdit;

  /// No description provided for @staffSearch.
  ///
  /// In en, this message translates to:
  /// **'Search staff'**
  String get staffSearch;

  /// No description provided for @staffRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get staffRole;

  /// No description provided for @staffCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission (%)'**
  String get staffCommission;

  /// No description provided for @staffCanPos.
  ///
  /// In en, this message translates to:
  /// **'Can use POS Terminal'**
  String get staffCanPos;

  /// No description provided for @staffPassword.
  ///
  /// In en, this message translates to:
  /// **'Password (for staff login)'**
  String get staffPassword;

  /// No description provided for @staffPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get staffPasswordShort;

  /// No description provided for @staffNone.
  ///
  /// In en, this message translates to:
  /// **'No staff yet'**
  String get staffNone;

  /// No description provided for @staffNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to create the first staff member.'**
  String get staffNoneMessage;

  /// No description provided for @staffDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Their POS access and appointment schedules will be permanently revoked.'**
  String get staffDeleteMessage;

  /// No description provided for @staffStatusOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get staffStatusOnLeave;

  /// No description provided for @staffStatusBreak.
  ///
  /// In en, this message translates to:
  /// **'On break'**
  String get staffStatusBreak;

  /// No description provided for @staffBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get staffBio;

  /// No description provided for @productAdd.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get productAdd;

  /// No description provided for @productEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get productEdit;

  /// No description provided for @productSearch.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get productSearch;

  /// No description provided for @productSku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get productSku;

  /// No description provided for @productBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get productBrand;

  /// No description provided for @productCost.
  ///
  /// In en, this message translates to:
  /// **'Cost price'**
  String get productCost;

  /// No description provided for @productSelling.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get productSelling;

  /// No description provided for @productStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get productStock;

  /// No description provided for @productLowLevel.
  ///
  /// In en, this message translates to:
  /// **'Low stock level'**
  String get productLowLevel;

  /// No description provided for @productSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get productSupplier;

  /// No description provided for @productNone.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get productNone;

  /// No description provided for @productNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to create your first product.'**
  String get productNoneMessage;

  /// No description provided for @productDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this product? This cannot be undone.'**
  String get productDeleteMessage;

  /// No description provided for @productInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get productInStock;

  /// No description provided for @productLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get productLowStock;

  /// No description provided for @productOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get productOutOfStock;

  /// No description provided for @productStockIn.
  ///
  /// In en, this message translates to:
  /// **'Stock in'**
  String get productStockIn;

  /// No description provided for @productAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust stock'**
  String get productAdjust;

  /// No description provided for @productQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get productQuantity;

  /// No description provided for @productReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get productReason;

  /// No description provided for @productDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get productDamaged;

  /// No description provided for @productLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get productLost;

  /// No description provided for @productCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get productCorrection;

  /// No description provided for @productStockUnits.
  ///
  /// In en, this message translates to:
  /// **'{n} in stock'**
  String productStockUnits(String n);

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @ledgerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get ledgerSearch;

  /// No description provided for @ledgerDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get ledgerDateRange;

  /// No description provided for @ledgerClearDates.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get ledgerClearDates;

  /// No description provided for @incomeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get incomeTotal;

  /// No description provided for @incomeService.
  ///
  /// In en, this message translates to:
  /// **'Service income'**
  String get incomeService;

  /// No description provided for @incomeProduct.
  ///
  /// In en, this message translates to:
  /// **'Product income'**
  String get incomeProduct;

  /// No description provided for @incomeNone.
  ///
  /// In en, this message translates to:
  /// **'No income records'**
  String get incomeNone;

  /// No description provided for @expenseTotal.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get expenseTotal;

  /// No description provided for @expenseThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get expenseThisMonth;

  /// No description provided for @expenseCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get expenseCategoryCount;

  /// No description provided for @expenseNone.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get expenseNone;

  /// No description provided for @expenseNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to record an expense.'**
  String get expenseNoneMessage;

  /// No description provided for @expenseAdd.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseAdd;

  /// No description provided for @expenseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseEdit;

  /// No description provided for @expenseTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get expenseTitleField;

  /// No description provided for @expensePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get expensePayment;

  /// No description provided for @expenseDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense? This cannot be undone.'**
  String get expenseDeleteMessage;

  /// No description provided for @txCount.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get txCount;

  /// No description provided for @txReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get txReceived;

  /// No description provided for @txRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get txRefunded;

  /// No description provided for @txNone.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get txNone;

  /// No description provided for @txPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get txPayment;

  /// No description provided for @txRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get txRefund;

  /// No description provided for @txSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get txSuccessful;

  /// No description provided for @txFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get txFailed;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payCash;

  /// No description provided for @payCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get payCard;

  /// No description provided for @payBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get payBank;

  /// No description provided for @payDigital.
  ///
  /// In en, this message translates to:
  /// **'Digital / QR'**
  String get payDigital;

  /// No description provided for @typeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get typeService;

  /// No description provided for @typeProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get typeProduct;

  /// No description provided for @apptAdd.
  ///
  /// In en, this message translates to:
  /// **'New appointment'**
  String get apptAdd;

  /// No description provided for @apptEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit appointment'**
  String get apptEdit;

  /// No description provided for @apptSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by client, phone or number'**
  String get apptSearch;

  /// No description provided for @apptNone.
  ///
  /// In en, this message translates to:
  /// **'No appointments'**
  String get apptNone;

  /// No description provided for @apptNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another day or status, or tap New to book one.'**
  String get apptNoneMessage;

  /// No description provided for @apptStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get apptStatusOpen;

  /// No description provided for @apptStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get apptStatusApproved;

  /// No description provided for @apptStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get apptStatusInProgress;

  /// No description provided for @apptStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get apptStatusDone;

  /// No description provided for @apptStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get apptStatusCancelled;

  /// No description provided for @apptApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get apptApprove;

  /// No description provided for @apptStart.
  ///
  /// In en, this message translates to:
  /// **'Start service'**
  String get apptStart;

  /// No description provided for @apptComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get apptComplete;

  /// No description provided for @apptNeedsPayment.
  ///
  /// In en, this message translates to:
  /// **'Take payment with Checkout first, then it can be completed.'**
  String get apptNeedsPayment;

  /// No description provided for @apptCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment'**
  String get apptCancel;

  /// No description provided for @apptCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get apptCancelReason;

  /// No description provided for @apptCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this appointment?'**
  String get apptCancelConfirm;

  /// No description provided for @apptKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get apptKeep;

  /// No description provided for @apptCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get apptCheckout;

  /// No description provided for @apptServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get apptServices;

  /// No description provided for @apptSelectServices.
  ///
  /// In en, this message translates to:
  /// **'Select services'**
  String get apptSelectServices;

  /// No description provided for @apptNeedService.
  ///
  /// In en, this message translates to:
  /// **'Select at least one service.'**
  String get apptNeedService;

  /// No description provided for @apptStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get apptStaff;

  /// No description provided for @apptAnyStaff.
  ///
  /// In en, this message translates to:
  /// **'Any staff'**
  String get apptAnyStaff;

  /// No description provided for @apptDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get apptDuration;

  /// No description provided for @apptTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get apptTotal;

  /// No description provided for @apptAnyDay.
  ///
  /// In en, this message translates to:
  /// **'All days'**
  String get apptAnyDay;

  /// No description provided for @apptPickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get apptPickDay;

  /// No description provided for @apptListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list of services or staff.'**
  String get apptListLoadFailed;

  /// No description provided for @coIncludeAppt.
  ///
  /// In en, this message translates to:
  /// **'Include the appointment services'**
  String get coIncludeAppt;

  /// No description provided for @coSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get coSubtotal;

  /// No description provided for @coDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount (Rs.)'**
  String get coDiscount;

  /// No description provided for @coDiscountTooBig.
  ///
  /// In en, this message translates to:
  /// **'Discount cannot be more than the subtotal.'**
  String get coDiscountTooBig;

  /// No description provided for @coGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get coGrandTotal;

  /// No description provided for @coPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get coPaidAmount;

  /// No description provided for @coBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get coBalance;

  /// No description provided for @coChange.
  ///
  /// In en, this message translates to:
  /// **'Change to return'**
  String get coChange;

  /// No description provided for @coComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete Checkout'**
  String get coComplete;

  /// No description provided for @coFullRequired.
  ///
  /// In en, this message translates to:
  /// **'Full payment is required to complete.'**
  String get coFullRequired;

  /// No description provided for @coOnlineOnly.
  ///
  /// In en, this message translates to:
  /// **'This sale needs internet (web orders, bank or digital payment). Cash and card sales work offline.'**
  String get coOnlineOnly;

  /// No description provided for @coOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get coOutOfStock;

  /// No description provided for @coOnlyUnits.
  ///
  /// In en, this message translates to:
  /// **'Only {n} units available'**
  String coOnlyUnits(String n);

  /// No description provided for @coReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get coReceipt;

  /// No description provided for @coInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get coInvoiceNumber;

  /// No description provided for @coPaidStatus.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get coPaidStatus;

  /// No description provided for @coPartialStatus.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get coPartialStatus;

  /// No description provided for @coUnpaidStatus.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get coUnpaidStatus;

  /// No description provided for @coShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get coShare;

  /// No description provided for @coWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get coWhatsApp;

  /// No description provided for @coNewSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get coNewSale;

  /// No description provided for @coDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get coDone;

  /// No description provided for @coPickEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pick.'**
  String get coPickEmpty;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRole;

  /// No description provided for @profileBusinesses.
  ///
  /// In en, this message translates to:
  /// **'My businesses'**
  String get profileBusinesses;

  /// No description provided for @profileCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get profileCurrent;

  /// No description provided for @profileSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch business?'**
  String get profileSwitchTitle;

  /// No description provided for @profileSwitchMessage.
  ///
  /// In en, this message translates to:
  /// **'You will see the data of {name}.'**
  String profileSwitchMessage(String name);

  /// No description provided for @profileSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get profileSwitch;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out of this phone?'**
  String get profileLogoutConfirm;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get profileLoadFailed;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifTitle;

  /// No description provided for @notifNone.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notifNone;

  /// No description provided for @notifNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up.'**
  String get notifNoneMessage;

  /// No description provided for @notifMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notifMarkAll;

  /// No description provided for @packagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get packagesTitle;

  /// No description provided for @packagesCurrent.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get packagesCurrent;

  /// No description provided for @packagesMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get packagesMonthly;

  /// No description provided for @packagesYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get packagesYearly;

  /// No description provided for @packagesPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get packagesPerMonth;

  /// No description provided for @packagesPerYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get packagesPerYear;

  /// No description provided for @packagesPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get packagesPopular;

  /// No description provided for @packagesRequest.
  ///
  /// In en, this message translates to:
  /// **'Request upgrade'**
  String get packagesRequest;

  /// No description provided for @packagesRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. We will contact you.'**
  String get packagesRequestSent;

  /// No description provided for @packagesNone.
  ///
  /// In en, this message translates to:
  /// **'No plans available'**
  String get packagesNone;

  /// No description provided for @packagesNotes.
  ///
  /// In en, this message translates to:
  /// **'Note for us (optional)'**
  String get packagesNotes;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General Settings'**
  String get settingsGeneral;

  /// No description provided for @settingsGeneralSub.
  ///
  /// In en, this message translates to:
  /// **'Salon profile, operating hours, currency, tax rates, and regional format.'**
  String get settingsGeneralSub;

  /// No description provided for @settingsCategories.
  ///
  /// In en, this message translates to:
  /// **'Category Settings'**
  String get settingsCategories;

  /// No description provided for @settingsCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'Manage product categories and salon service categories, classifications, and active states.'**
  String get settingsCategoriesSub;

  /// No description provided for @settingsReferrals.
  ///
  /// In en, this message translates to:
  /// **'Referrals & Rewards'**
  String get settingsReferrals;

  /// No description provided for @settingsReferralsSub.
  ///
  /// In en, this message translates to:
  /// **'Share your referral code, invite fellow salons, and earn free monthly subscriptions.'**
  String get settingsReferralsSub;

  /// No description provided for @settingsSalonName.
  ///
  /// In en, this message translates to:
  /// **'Salon Business Name'**
  String get settingsSalonName;

  /// No description provided for @settingsAddress.
  ///
  /// In en, this message translates to:
  /// **'Physical Address / Branch'**
  String get settingsAddress;

  /// No description provided for @settingsTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Default Service Tax (%)'**
  String get settingsTaxRate;

  /// No description provided for @settingsTaxNote.
  ///
  /// In en, this message translates to:
  /// **'Saved, but POS Terminal does not add tax yet (same as the web).'**
  String get settingsTaxNote;

  /// No description provided for @settingsOpening.
  ///
  /// In en, this message translates to:
  /// **'Standard Opening Time'**
  String get settingsOpening;

  /// No description provided for @settingsClosing.
  ///
  /// In en, this message translates to:
  /// **'Standard Closing Time'**
  String get settingsClosing;

  /// No description provided for @categoriesService.
  ///
  /// In en, this message translates to:
  /// **'Service categories'**
  String get categoriesService;

  /// No description provided for @categoriesProduct.
  ///
  /// In en, this message translates to:
  /// **'Product categories'**
  String get categoriesProduct;

  /// No description provided for @categoriesExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense categories'**
  String get categoriesExpense;

  /// No description provided for @categoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAdd;

  /// No description provided for @categoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoryEdit;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryLabel;

  /// No description provided for @categoryNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoryNoneYet;

  /// No description provided for @referralCode.
  ///
  /// In en, this message translates to:
  /// **'Your referral code'**
  String get referralCode;

  /// No description provided for @coPickApptTitle.
  ///
  /// In en, this message translates to:
  /// **'Open appointments'**
  String get coPickApptTitle;

  /// No description provided for @coNoOpenAppts.
  ///
  /// In en, this message translates to:
  /// **'No appointments waiting for checkout.'**
  String get coNoOpenAppts;

  /// No description provided for @coClearAppt.
  ///
  /// In en, this message translates to:
  /// **'Remove appointment'**
  String get coClearAppt;

  /// No description provided for @settingsBusinessHours.
  ///
  /// In en, this message translates to:
  /// **'Business hours'**
  String get settingsBusinessHours;

  /// No description provided for @settingsClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get settingsClosed;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @settingsTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get settingsTimeZone;

  /// No description provided for @servicePopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get servicePopular;

  /// No description provided for @customerVisitCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 visit} other{{n} visits}}'**
  String customerVisitCount(int n);

  /// No description provided for @apptStatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get apptStatToday;

  /// No description provided for @apptStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get apptStatTotal;

  /// No description provided for @apptStatUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get apptStatUpcoming;

  /// No description provided for @apptStatCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get apptStatCancelled;

  /// No description provided for @productStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total products'**
  String get productStatTotal;

  /// No description provided for @productStatActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get productStatActive;

  /// No description provided for @productStatLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get productStatLow;

  /// No description provided for @productStatOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get productStatOut;

  /// No description provided for @notifTabAll.
  ///
  /// In en, this message translates to:
  /// **'All ({n})'**
  String notifTabAll(String n);

  /// No description provided for @notifTabUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread ({n})'**
  String notifTabUnread(String n);

  /// No description provided for @notifNoUnread.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications'**
  String get notifNoUnread;

  /// No description provided for @settingsSharedWeb.
  ///
  /// In en, this message translates to:
  /// **'Shared Web'**
  String get settingsSharedWeb;

  /// No description provided for @settingsSharedWebSub.
  ///
  /// In en, this message translates to:
  /// **'Public salon booking website, custom slug, brand theme, booking rules, and social SEO.'**
  String get settingsSharedWebSub;

  /// No description provided for @sharedWebPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get sharedWebPublished;

  /// No description provided for @sharedWebDraft.
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get sharedWebDraft;

  /// No description provided for @sharedWebLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get sharedWebLinkCopied;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @serverSlowWait.
  ///
  /// In en, this message translates to:
  /// **'Server is slow, please wait…'**
  String get serverSlowWait;

  /// No description provided for @sharedWebStoreLink.
  ///
  /// In en, this message translates to:
  /// **'Public store link'**
  String get sharedWebStoreLink;

  /// No description provided for @sharedWebCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get sharedWebCopyLink;

  /// No description provided for @sharedWebLinkDraftHint.
  ///
  /// In en, this message translates to:
  /// **'This link works after you publish the page.'**
  String get sharedWebLinkDraftHint;

  /// No description provided for @sharedWebPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get sharedWebPublish;

  /// No description provided for @sharedWebUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get sharedWebUnpublish;

  /// No description provided for @sharedWebShow.
  ///
  /// In en, this message translates to:
  /// **'Show on the page'**
  String get sharedWebShow;

  /// No description provided for @sharedWebShowPrices.
  ///
  /// In en, this message translates to:
  /// **'Show prices'**
  String get sharedWebShowPrices;

  /// No description provided for @sharedWebOnlineBooking.
  ///
  /// In en, this message translates to:
  /// **'Allow online booking'**
  String get sharedWebOnlineBooking;

  /// No description provided for @sharedWebNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'Bookings need approval'**
  String get sharedWebNeedsApproval;

  /// No description provided for @sharedWebDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sharedWebDescription;

  /// No description provided for @coTabProducts.
  ///
  /// In en, this message translates to:
  /// **'Retail Products'**
  String get coTabProducts;

  /// No description provided for @coTabServices.
  ///
  /// In en, this message translates to:
  /// **'Extra Services'**
  String get coTabServices;

  /// No description provided for @packagesSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch to this plan'**
  String get packagesSwitch;

  /// No description provided for @bioOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable biometric login?'**
  String get bioOfferTitle;

  /// No description provided for @bioOfferMessage.
  ///
  /// In en, this message translates to:
  /// **'Open the app with your fingerprint or face next time. Your password is never saved on this phone.'**
  String get bioOfferMessage;

  /// No description provided for @bioEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get bioEnable;

  /// No description provided for @bioNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get bioNotNow;

  /// No description provided for @bioSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric login'**
  String get bioSwitchTitle;

  /// No description provided for @bioSwitchSub.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or face'**
  String get bioSwitchSub;

  /// No description provided for @bioReasonEnable.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn on biometric login'**
  String get bioReasonEnable;

  /// No description provided for @bioReasonUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock Salora POS'**
  String get bioReasonUnlock;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'App locked'**
  String get unlockTitle;

  /// No description provided for @unlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face to continue'**
  String get unlockSubtitle;

  /// No description provided for @unlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify. Try again.'**
  String get unlockFailed;

  /// No description provided for @unlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockButton;

  /// No description provided for @unlockUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Use password instead'**
  String get unlockUsePassword;

  /// No description provided for @coSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get coSharePdf;

  /// No description provided for @coCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get coCategoryAll;

  /// No description provided for @coCashFull.
  ///
  /// In en, this message translates to:
  /// **'Cash Full'**
  String get coCashFull;

  /// No description provided for @coCardFull.
  ///
  /// In en, this message translates to:
  /// **'Card Full'**
  String get coCardFull;

  /// No description provided for @errScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'This part could not be shown'**
  String get errScreenTitle;

  /// No description provided for @errScreenBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Go back and try again.'**
  String get errScreenBody;

  /// No description provided for @limitStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff Limit'**
  String get limitStaff;

  /// No description provided for @limitServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get limitServices;

  /// No description provided for @limitProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get limitProducts;

  /// No description provided for @planLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Package upgrade needed'**
  String get planLockedTitle;

  /// No description provided for @planLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Your current package does not include this feature.'**
  String get planLockedBody;

  /// No description provided for @planUpgradeButton.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Package'**
  String get planUpgradeButton;

  /// No description provided for @settingsStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff Settings'**
  String get settingsStaff;

  /// No description provided for @settingsStaffSub.
  ///
  /// In en, this message translates to:
  /// **'Staff role permissions, POS checkout access, login policies, and shift rules.'**
  String get settingsStaffSub;

  /// No description provided for @settingsLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout Settings'**
  String get settingsLayout;

  /// No description provided for @settingsLayoutSub.
  ///
  /// In en, this message translates to:
  /// **'POS receipt templates, invoice branding, compact views, and print layouts.'**
  String get settingsLayoutSub;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'SMS reminders, automated booking confirmations, customer alerts, and email notifications.'**
  String get settingsNotificationsSub;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecuritySub.
  ///
  /// In en, this message translates to:
  /// **'Biometric login and auto-lock time on this phone.'**
  String get settingsSecuritySub;

  /// No description provided for @settingsResetDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset Defaults'**
  String get settingsResetDefaults;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset these settings to the defaults? Your current values will be replaced.'**
  String get settingsResetConfirm;

  /// No description provided for @layoutSave.
  ///
  /// In en, this message translates to:
  /// **'Save Layout Settings'**
  String get layoutSave;

  /// No description provided for @layoutTemplate.
  ///
  /// In en, this message translates to:
  /// **'Invoice template'**
  String get layoutTemplate;

  /// No description provided for @templateModern.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get templateModern;

  /// No description provided for @templateThermal.
  ///
  /// In en, this message translates to:
  /// **'Thermal'**
  String get templateThermal;

  /// No description provided for @templateLuxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury'**
  String get templateLuxury;

  /// No description provided for @layoutCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact Table Rows'**
  String get layoutCompact;

  /// No description provided for @layoutShowLogo.
  ///
  /// In en, this message translates to:
  /// **'Print Salon Logo on Top of Invoice'**
  String get layoutShowLogo;

  /// No description provided for @layoutShowStylist.
  ///
  /// In en, this message translates to:
  /// **'Show Assigned Stylist Name on Customer Receipt'**
  String get layoutShowStylist;

  /// No description provided for @layoutShowDuration.
  ///
  /// In en, this message translates to:
  /// **'Display Duration on Receipt Line Items'**
  String get layoutShowDuration;

  /// No description provided for @layoutHeader.
  ///
  /// In en, this message translates to:
  /// **'Receipt Top Header Note'**
  String get layoutHeader;

  /// No description provided for @layoutFooter.
  ///
  /// In en, this message translates to:
  /// **'Receipt Footer Disclaimer / Social Handles'**
  String get layoutFooter;

  /// No description provided for @nsSave.
  ///
  /// In en, this message translates to:
  /// **'Save Notification Settings'**
  String get nsSave;

  /// No description provided for @nsInAppSection.
  ///
  /// In en, this message translates to:
  /// **'In-app notifications'**
  String get nsInAppSection;

  /// No description provided for @nsInAppAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get nsInAppAppointments;

  /// No description provided for @nsInAppLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get nsInAppLowStock;

  /// No description provided for @nsInAppPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get nsInAppPayments;

  /// No description provided for @nsCustomerSection.
  ///
  /// In en, this message translates to:
  /// **'Customer messages'**
  String get nsCustomerSection;

  /// No description provided for @nsBookingSms.
  ///
  /// In en, this message translates to:
  /// **'Send Booking Confirmation SMS'**
  String get nsBookingSms;

  /// No description provided for @nsReminderSms.
  ///
  /// In en, this message translates to:
  /// **'Send Appointment Reminder SMS'**
  String get nsReminderSms;

  /// No description provided for @nsReminderTiming.
  ///
  /// In en, this message translates to:
  /// **'Reminder Timing'**
  String get nsReminderTiming;

  /// No description provided for @nsHoursBefore.
  ///
  /// In en, this message translates to:
  /// **'{h} hour(s) before'**
  String nsHoursBefore(int h);

  /// No description provided for @nsWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Enable WhatsApp Direct Share Links'**
  String get nsWhatsapp;

  /// No description provided for @nsEmailSection.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get nsEmailSection;

  /// No description provided for @nsLowStockEmail.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Product Alert Emails'**
  String get nsLowStockEmail;

  /// No description provided for @nsManagerEmail.
  ///
  /// In en, this message translates to:
  /// **'Manager Notification Email'**
  String get nsManagerEmail;

  /// No description provided for @ssRoles.
  ///
  /// In en, this message translates to:
  /// **'Staff Roles'**
  String get ssRoles;

  /// No description provided for @ssMatrix.
  ///
  /// In en, this message translates to:
  /// **'Permission Matrix'**
  String get ssMatrix;

  /// No description provided for @ssPolicies.
  ///
  /// In en, this message translates to:
  /// **'Login & Shift Policies'**
  String get ssPolicies;

  /// No description provided for @roleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Role'**
  String get roleAdd;

  /// No description provided for @roleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Role'**
  String get roleEdit;

  /// No description provided for @roleName.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get roleName;

  /// No description provided for @roleDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get roleDescription;

  /// No description provided for @roleDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this role? Staff using it may lose access.'**
  String get roleDeleteConfirm;

  /// No description provided for @roleNone.
  ///
  /// In en, this message translates to:
  /// **'No roles yet'**
  String get roleNone;

  /// No description provided for @roleBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get roleBuiltIn;

  /// No description provided for @ssPickRole.
  ///
  /// In en, this message translates to:
  /// **'Select a role'**
  String get ssPickRole;

  /// No description provided for @ssSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get ssSelectAll;

  /// No description provided for @ssDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get ssDeselectAll;

  /// No description provided for @ssSavePermissions.
  ///
  /// In en, this message translates to:
  /// **'Save permissions'**
  String get ssSavePermissions;

  /// No description provided for @pgAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get pgAppointments;

  /// No description provided for @pgPos.
  ///
  /// In en, this message translates to:
  /// **'POS & Checkout'**
  String get pgPos;

  /// No description provided for @pgInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory & Services'**
  String get pgInventory;

  /// No description provided for @pgCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers & Financials'**
  String get pgCustomers;

  /// No description provided for @permViewAppointments.
  ///
  /// In en, this message translates to:
  /// **'View appointments'**
  String get permViewAppointments;

  /// No description provided for @permCreateAppointments.
  ///
  /// In en, this message translates to:
  /// **'Create appointments'**
  String get permCreateAppointments;

  /// No description provided for @permEditCancelAppointments.
  ///
  /// In en, this message translates to:
  /// **'Edit / cancel appointments'**
  String get permEditCancelAppointments;

  /// No description provided for @permCheckoutAppointments.
  ///
  /// In en, this message translates to:
  /// **'Check out appointments'**
  String get permCheckoutAppointments;

  /// No description provided for @permAccessPosCheckout.
  ///
  /// In en, this message translates to:
  /// **'Access POS checkout'**
  String get permAccessPosCheckout;

  /// No description provided for @permApplyDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Apply discounts'**
  String get permApplyDiscounts;

  /// No description provided for @permProcessRefunds.
  ///
  /// In en, this message translates to:
  /// **'Process refunds'**
  String get permProcessRefunds;

  /// No description provided for @permReprintReceipts.
  ///
  /// In en, this message translates to:
  /// **'Reprint receipts'**
  String get permReprintReceipts;

  /// No description provided for @permViewProducts.
  ///
  /// In en, this message translates to:
  /// **'View products'**
  String get permViewProducts;

  /// No description provided for @permManageInventory.
  ///
  /// In en, this message translates to:
  /// **'Manage inventory'**
  String get permManageInventory;

  /// No description provided for @permManageServices.
  ///
  /// In en, this message translates to:
  /// **'Manage services'**
  String get permManageServices;

  /// No description provided for @permViewCustomers.
  ///
  /// In en, this message translates to:
  /// **'View customers'**
  String get permViewCustomers;

  /// No description provided for @permManageCustomers.
  ///
  /// In en, this message translates to:
  /// **'Manage customers'**
  String get permManageCustomers;

  /// No description provided for @permViewFinancialLedger.
  ///
  /// In en, this message translates to:
  /// **'View financial ledger'**
  String get permViewFinancialLedger;

  /// No description provided for @permManageStaff.
  ///
  /// In en, this message translates to:
  /// **'Manage staff & settings'**
  String get permManageStaff;

  /// No description provided for @ssPoliciesLocalNote.
  ///
  /// In en, this message translates to:
  /// **'These policies are saved on this phone only. They are not enforced yet.'**
  String get ssPoliciesLocalNote;

  /// No description provided for @ssPoliciesHint.
  ///
  /// In en, this message translates to:
  /// **'Same as the web: these are reminders for your team.'**
  String get ssPoliciesHint;

  /// No description provided for @polRequirePin.
  ///
  /// In en, this message translates to:
  /// **'Require Staff PIN for Checkout Transactions'**
  String get polRequirePin;

  /// No description provided for @polAutoLogout.
  ///
  /// In en, this message translates to:
  /// **'Auto-logout after idle (minutes)'**
  String get polAutoLogout;

  /// No description provided for @polWorkingHours.
  ///
  /// In en, this message translates to:
  /// **'Restrict login to working hours'**
  String get polWorkingHours;

  /// No description provided for @polOwnBookings.
  ///
  /// In en, this message translates to:
  /// **'Staff can only view own bookings'**
  String get polOwnBookings;

  /// No description provided for @polAutoAssign.
  ///
  /// In en, this message translates to:
  /// **'Auto-assign walk-ins'**
  String get polAutoAssign;

  /// No description provided for @polEnforceBreaks.
  ///
  /// In en, this message translates to:
  /// **'Enforce break schedule'**
  String get polEnforceBreaks;

  /// No description provided for @polBreakMinutes.
  ///
  /// In en, this message translates to:
  /// **'Mandatory break duration (minutes)'**
  String get polBreakMinutes;

  /// No description provided for @polSave.
  ///
  /// In en, this message translates to:
  /// **'Save Staff Policies'**
  String get polSave;

  /// No description provided for @secIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock after idle'**
  String get secIdleTitle;

  /// No description provided for @secMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m} minutes'**
  String secMinutes(int m);

  /// No description provided for @secIdleHint.
  ///
  /// In en, this message translates to:
  /// **'With biometric login on the app locks; otherwise you are signed out.'**
  String get secIdleHint;

  /// No description provided for @logoUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload logo'**
  String get logoUpload;

  /// No description provided for @logoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get logoRemove;

  /// No description provided for @logoRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove the salon logo?'**
  String get logoRemoveConfirm;

  /// No description provided for @logoInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a PNG, JPG, WEBP or GIF image up to 5 MB.'**
  String get logoInvalid;

  /// No description provided for @notifClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notifClearAll;

  /// No description provided for @notifClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all notifications?'**
  String get notifClearConfirm;

  /// No description provided for @notifView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get notifView;

  /// No description provided for @platformMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Scheduled maintenance is in progress.'**
  String get platformMaintenance;

  /// No description provided for @shareCatalog.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareCatalog;

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get shareCopied;

  /// No description provided for @shareNoSlug.
  ///
  /// In en, this message translates to:
  /// **'Set up Shared Web in Settings first.'**
  String get shareNoSlug;

  /// No description provided for @commonView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get commonView;

  /// No description provided for @coWalkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Walk-in Customer'**
  String get coWalkInTitle;

  /// No description provided for @coWalkInBody.
  ///
  /// In en, this message translates to:
  /// **'New sale without an appointment.'**
  String get coWalkInBody;

  /// No description provided for @coLoadAppointment.
  ///
  /// In en, this message translates to:
  /// **'Load Appointment'**
  String get coLoadAppointment;

  /// No description provided for @coApptLoaded.
  ///
  /// In en, this message translates to:
  /// **'Appointment loaded'**
  String get coApptLoaded;

  /// No description provided for @coSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products or SKU'**
  String get coSearchProducts;

  /// No description provided for @coSearchServices.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get coSearchServices;

  /// No description provided for @coSku.
  ///
  /// In en, this message translates to:
  /// **'SKU: {sku}'**
  String coSku(Object sku);

  /// No description provided for @coAddToCart.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get coAddToCart;

  /// No description provided for @coShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get coShowMore;

  /// No description provided for @coCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get coCart;

  /// No description provided for @coCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'The cart is empty. Add products or services above.'**
  String get coCartEmpty;

  /// No description provided for @coCustomerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get coCustomerDetails;

  /// No description provided for @coClientName.
  ///
  /// In en, this message translates to:
  /// **'Client name (optional)'**
  String get coClientName;

  /// No description provided for @coWhatsAppPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone (for WhatsApp receipt)'**
  String get coWhatsAppPhone;

  /// No description provided for @coBillingBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Billing Breakdown'**
  String get coBillingBreakdown;

  /// No description provided for @coPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get coPayments;

  /// No description provided for @coPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get coPaymentMethod;

  /// No description provided for @coTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get coTotalPaid;

  /// No description provided for @coResetPos.
  ///
  /// In en, this message translates to:
  /// **'Reset POS'**
  String get coResetPos;

  /// No description provided for @coResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear the cart and start a new sale?'**
  String get coResetConfirm;

  /// No description provided for @coNoProductsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No retail products available in this category.'**
  String get coNoProductsInCategory;

  /// No description provided for @coNoServicesMatch.
  ///
  /// In en, this message translates to:
  /// **'No services found matching \"{q}\".'**
  String coNoServicesMatch(Object q);

  /// No description provided for @coNoProductsMatch.
  ///
  /// In en, this message translates to:
  /// **'No retail products found matching \"{q}\".'**
  String coNoProductsMatch(Object q);

  /// No description provided for @coAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String coAdded(Object name);

  /// No description provided for @coMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get coMethodCash;

  /// No description provided for @coMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Credit/Debit Card'**
  String get coMethodCard;

  /// No description provided for @coMethodBank.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get coMethodBank;

  /// No description provided for @coMethodDigital.
  ///
  /// In en, this message translates to:
  /// **'Digital/QR'**
  String get coMethodDigital;

  /// No description provided for @gsTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Salon Profile'**
  String get gsTabProfile;

  /// No description provided for @gsTabFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial & Regional'**
  String get gsTabFinancial;

  /// No description provided for @gsTabOperations.
  ///
  /// In en, this message translates to:
  /// **'Daily Operations'**
  String get gsTabOperations;

  /// No description provided for @gsPhone.
  ///
  /// In en, this message translates to:
  /// **'Official Phone Number'**
  String get gsPhone;

  /// No description provided for @gsEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact Email'**
  String get gsEmail;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings Saved!'**
  String get settingsSaved;

  /// No description provided for @gsLogo.
  ///
  /// In en, this message translates to:
  /// **'Salon Logo'**
  String get gsLogo;

  /// No description provided for @logoHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPG, WEBP or GIF, max 5 MB.'**
  String get logoHint;

  /// No description provided for @logoUploaded.
  ///
  /// In en, this message translates to:
  /// **'Logo uploaded'**
  String get logoUploaded;

  /// No description provided for @logoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Logo removed'**
  String get logoRemoved;

  /// No description provided for @gsLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'Also changes the app language on this phone.'**
  String get gsLanguageNote;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @settingsAppOnly.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get settingsAppOnly;

  /// No description provided for @commonFixErrors.
  ///
  /// In en, this message translates to:
  /// **'Please fix the marked fields.'**
  String get commonFixErrors;

  /// No description provided for @catTabProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get catTabProduct;

  /// No description provided for @catTabService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get catTabService;

  /// No description provided for @catTabExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get catTabExpense;

  /// No description provided for @categoryItems.
  ///
  /// In en, this message translates to:
  /// **'{n} items'**
  String categoryItems(Object n);

  /// No description provided for @refShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Your Code'**
  String get refShareTitle;

  /// No description provided for @refCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get refCopy;

  /// No description provided for @refCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get refCopied;

  /// No description provided for @refWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Invite via WhatsApp'**
  String get refWhatsApp;

  /// No description provided for @refInviteText.
  ///
  /// In en, this message translates to:
  /// **'Join Salora, the salon POS I use. Register with my referral code {code} and we both get rewarded. {link}'**
  String refInviteText(Object code, Object link);

  /// No description provided for @refTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Referrals'**
  String get refTotal;

  /// No description provided for @refSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Successful Activations'**
  String get refSuccessful;

  /// No description provided for @refRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards Earned'**
  String get refRewards;

  /// No description provided for @refHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How the Referral Program Works'**
  String get refHowTitle;

  /// No description provided for @refStep1.
  ///
  /// In en, this message translates to:
  /// **'Share Your Code'**
  String get refStep1;

  /// No description provided for @refStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Send your referral code to other salon owners.'**
  String get refStep1Body;

  /// No description provided for @refStep2.
  ///
  /// In en, this message translates to:
  /// **'They Register'**
  String get refStep2;

  /// No description provided for @refStep2Body.
  ///
  /// In en, this message translates to:
  /// **'They sign up for Salora using your code.'**
  String get refStep2Body;

  /// No description provided for @refStep3.
  ///
  /// In en, this message translates to:
  /// **'Both Get Rewarded'**
  String get refStep3;

  /// No description provided for @refStep3Body.
  ///
  /// In en, this message translates to:
  /// **'When their account is activated, you both earn free subscription time.'**
  String get refStep3Body;

  /// No description provided for @refHistory.
  ///
  /// In en, this message translates to:
  /// **'Referred Salons History'**
  String get refHistory;

  /// No description provided for @refNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No Referrals Yet'**
  String get refNoneYet;

  /// No description provided for @sharedWebSeoTitle.
  ///
  /// In en, this message translates to:
  /// **'SEO title'**
  String get sharedWebSeoTitle;

  /// No description provided for @sharedWebSeoDesc.
  ///
  /// In en, this message translates to:
  /// **'SEO description'**
  String get sharedWebSeoDesc;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem (error {code}). Please try again later.'**
  String errorServer(Object code);

  /// No description provided for @roleStaffCount.
  ///
  /// In en, this message translates to:
  /// **'{n} staff'**
  String roleStaffCount(Object n);

  /// No description provided for @loginForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your account does not have permission to access the portal. Please contact your salon owner.'**
  String get loginForbidden;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @bioNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint or face is set up on this phone. Add one in the phone\'s Settings to use biometric login.'**
  String get bioNotSetUp;

  /// Bottom nav label. Keep it ONE short word (fits 1/5 of a 360 dp phone).
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboardShort;

  /// Bottom nav label, one short word.
  ///
  /// In en, this message translates to:
  /// **'Appt'**
  String get navAppointmentsShort;

  /// No description provided for @navPosShort.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get navPosShort;

  /// Bottom nav label, one short word.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProductsShort;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetTitle;

  /// No description provided for @resetStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 3'**
  String resetStep(Object n);

  /// No description provided for @resetEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your account e-mail. We will send a 6-digit code.'**
  String get resetEmailHint;

  /// No description provided for @resetCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {email}.'**
  String resetCodeHint(Object email);

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get resetCode;

  /// No description provided for @resetCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits.'**
  String get resetCodeInvalid;

  /// No description provided for @resetResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resetResend;

  /// No description provided for @resetResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {s}s'**
  String resetResendIn(Object s);

  /// No description provided for @resetResent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent.'**
  String get resetResent;

  /// No description provided for @resetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get resetNewPassword;

  /// No description provided for @resetConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get resetConfirmPassword;

  /// No description provided for @resetPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get resetPasswordMismatch;

  /// No description provided for @resetContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resetContinue;

  /// No description provided for @resetSave.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get resetSave;

  /// No description provided for @resetDone.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new password.'**
  String get resetDone;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is slow to answer. Please try again in a moment.'**
  String get errorTimeout;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get passwordTooShort;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a salon account'**
  String get registerTitle;

  /// No description provided for @registerStepOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner Details'**
  String get registerStepOwner;

  /// No description provided for @registerStepOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get registerStepOtp;

  /// No description provided for @registerStepSalon.
  ///
  /// In en, this message translates to:
  /// **'Salon Details'**
  String get registerStepSalon;

  /// No description provided for @registerStepDone.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get registerStepDone;

  /// No description provided for @registerStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 4: {name}'**
  String registerStepOf(Object n, Object name);

  /// No description provided for @registerOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner Details'**
  String get registerOwnerTitle;

  /// No description provided for @registerOwnerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter your owner details to register your salon'**
  String get registerOwnerSubtitle;

  /// No description provided for @registerFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get registerFullName;

  /// No description provided for @registerFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kasun Perera'**
  String get registerFullNameHint;

  /// No description provided for @registerFullNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get registerFullNameError;

  /// No description provided for @registerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get registerEmail;

  /// No description provided for @registerMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile Phone'**
  String get registerMobile;

  /// No description provided for @registerConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get registerConfirmPassword;

  /// No description provided for @registerReferral.
  ///
  /// In en, this message translates to:
  /// **'Referral Code'**
  String get registerReferral;

  /// No description provided for @registerReferralHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. GLAM-7X9K2'**
  String get registerReferralHint;

  /// No description provided for @registerReferralChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking code…'**
  String get registerReferralChecking;

  /// No description provided for @registerReferredBy.
  ///
  /// In en, this message translates to:
  /// **'Referred by {name}'**
  String registerReferredBy(Object name);

  /// No description provided for @registerPartnerSalon.
  ///
  /// In en, this message translates to:
  /// **'Partner Salon'**
  String get registerPartnerSalon;

  /// No description provided for @registerReferralBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus Applied'**
  String get registerReferralBonus;

  /// No description provided for @registerReferralNotFound.
  ///
  /// In en, this message translates to:
  /// **'Referral code not found. You can proceed without one.'**
  String get registerReferralNotFound;

  /// No description provided for @registerTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service & Privacy Policy.'**
  String get registerTerms;

  /// No description provided for @registerTermsError.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the Terms of Service.'**
  String get registerTermsError;

  /// No description provided for @registerContinueVerify.
  ///
  /// In en, this message translates to:
  /// **'Continue to Verification'**
  String get registerContinueVerify;

  /// No description provided for @registerSendingCode.
  ///
  /// In en, this message translates to:
  /// **'Sending Code...'**
  String get registerSendingCode;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccount;

  /// No description provided for @registerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get registerSignIn;

  /// No description provided for @registerOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get registerOtpTitle;

  /// No description provided for @registerOtpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to verify your identity'**
  String get registerOtpSubtitle;

  /// No description provided for @registerYourEmail.
  ///
  /// In en, this message translates to:
  /// **'your email'**
  String get registerYourEmail;

  /// No description provided for @registerYourPhone.
  ///
  /// In en, this message translates to:
  /// **'your phone'**
  String get registerYourPhone;

  /// No description provided for @registerOtpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get registerOtpLabel;

  /// No description provided for @registerVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get registerVerify;

  /// No description provided for @registerVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get registerVerifying;

  /// No description provided for @registerEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get registerEditDetails;

  /// No description provided for @registerResend.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get registerResend;

  /// No description provided for @registerSalonTitle.
  ///
  /// In en, this message translates to:
  /// **'Salon Details'**
  String get registerSalonTitle;

  /// No description provided for @registerSalonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your salon location and basic details'**
  String get registerSalonSubtitle;

  /// No description provided for @registerSalonName.
  ///
  /// In en, this message translates to:
  /// **'Salon Name'**
  String get registerSalonName;

  /// No description provided for @registerSalonNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Glamour Hair & Beauty Lounge'**
  String get registerSalonNameHint;

  /// No description provided for @registerSalonNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your salon name.'**
  String get registerSalonNameError;

  /// No description provided for @registerSlug.
  ///
  /// In en, this message translates to:
  /// **'Public link name'**
  String get registerSlug;

  /// No description provided for @registerSlugChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking link name…'**
  String get registerSlugChecking;

  /// No description provided for @registerSlugFree.
  ///
  /// In en, this message translates to:
  /// **'This link name is available.'**
  String get registerSlugFree;

  /// No description provided for @registerSlugTaken.
  ///
  /// In en, this message translates to:
  /// **'This link name is already taken. Try another.'**
  String get registerSlugTaken;

  /// No description provided for @registerAddress.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get registerAddress;

  /// No description provided for @registerAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 45 Galle Road, Bambalapitiya'**
  String get registerAddressHint;

  /// No description provided for @registerAddressError.
  ///
  /// In en, this message translates to:
  /// **'Please enter the salon\'s street address.'**
  String get registerAddressError;

  /// No description provided for @registerCity.
  ///
  /// In en, this message translates to:
  /// **'City / Town'**
  String get registerCity;

  /// No description provided for @registerCityError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your city/town.'**
  String get registerCityError;

  /// No description provided for @registerDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get registerDistrict;

  /// No description provided for @registerSalonPhone.
  ///
  /// In en, this message translates to:
  /// **'Salon Phone'**
  String get registerSalonPhone;

  /// No description provided for @registerSalonEmail.
  ///
  /// In en, this message translates to:
  /// **'Salon Email'**
  String get registerSalonEmail;

  /// No description provided for @registerComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get registerComplete;

  /// No description provided for @registerCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating Salon Workspace...'**
  String get registerCreating;

  /// No description provided for @registerBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get registerBack;

  /// No description provided for @registerDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration Completed Successfully'**
  String get registerDoneTitle;

  /// No description provided for @registerDoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{salon} is ready to take bookings and sales.'**
  String registerDoneSubtitle(Object salon);

  /// No description provided for @registerAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get registerAdmin;

  /// No description provided for @registerShareEarn.
  ///
  /// In en, this message translates to:
  /// **'Share & Earn Free SaaS Months'**
  String get registerShareEarn;

  /// No description provided for @registerYourReferral.
  ///
  /// In en, this message translates to:
  /// **'Your Referral Code'**
  String get registerYourReferral;

  /// No description provided for @registerLaunch.
  ///
  /// In en, this message translates to:
  /// **'Launch POS Dashboard'**
  String get registerLaunch;

  /// No description provided for @registerDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard registration?'**
  String get registerDiscardTitle;

  /// No description provided for @registerDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'The details you typed will be lost.'**
  String get registerDiscardMessage;

  /// No description provided for @registerDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get registerDiscard;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0711415147 or 711415147'**
  String get phoneHint;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Sri Lankan number (e.g. 0711415147 or 711415147).'**
  String get phoneInvalid;

  /// No description provided for @navWebOrders.
  ///
  /// In en, this message translates to:
  /// **'Web Orders'**
  String get navWebOrders;

  /// No description provided for @orderAll.
  ///
  /// In en, this message translates to:
  /// **'All Orders'**
  String get orderAll;

  /// No description provided for @orderPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderPending;

  /// No description provided for @orderReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for Pickup'**
  String get orderReady;

  /// No description provided for @orderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderCompleted;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderCancelled;

  /// No description provided for @orderStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get orderStatTotal;

  /// No description provided for @orderSearch.
  ///
  /// In en, this message translates to:
  /// **'Search web orders...'**
  String get orderSearch;

  /// No description provided for @orderNone.
  ///
  /// In en, this message translates to:
  /// **'No web orders found'**
  String get orderNone;

  /// No description provided for @orderNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Product orders placed by customers on your Share Web store will appear here.'**
  String get orderNoneMessage;

  /// No description provided for @orderItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String orderItemsCount(num count);

  /// No description provided for @orderMarkReady.
  ///
  /// In en, this message translates to:
  /// **'Mark Ready'**
  String get orderMarkReady;

  /// No description provided for @orderMarkReadyFull.
  ///
  /// In en, this message translates to:
  /// **'Mark Ready for Pickup'**
  String get orderMarkReadyFull;

  /// No description provided for @orderProceedCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get orderProceedCheckout;

  /// No description provided for @orderPrintBill.
  ///
  /// In en, this message translates to:
  /// **'Print Bill'**
  String get orderPrintBill;

  /// No description provided for @orderPrintShare.
  ///
  /// In en, this message translates to:
  /// **'Print / Share Bill'**
  String get orderPrintShare;

  /// No description provided for @orderCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get orderCancel;

  /// No description provided for @orderCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel order #{number}?'**
  String orderCancelTitle(Object number);

  /// No description provided for @orderCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s order will be marked as Cancelled.'**
  String get orderCancelMessage;

  /// No description provided for @orderMarkedAs.
  ///
  /// In en, this message translates to:
  /// **'Order {number} marked as {status}.'**
  String orderMarkedAs(Object number, Object status);

  /// No description provided for @orderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order #{number}'**
  String orderTitle(Object number);

  /// No description provided for @orderCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get orderCustomer;

  /// No description provided for @orderTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get orderTotalAmount;

  /// No description provided for @orderPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Web Order Pickup'**
  String get orderPickupTitle;

  /// No description provided for @orderItemsLoaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item loaded into cart} other{{count} items loaded into cart}}'**
  String orderItemsLoaded(num count);

  /// No description provided for @orderSwitchWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Switch to Walk-in Sale'**
  String get orderSwitchWalkIn;

  /// No description provided for @orderAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'Web Order #{number} has already been checked out and completed.'**
  String orderAlreadyDone(Object number);

  /// No description provided for @orderWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'Web Order #{number} was cancelled and cannot be checked out.'**
  String orderWasCancelled(Object number);

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Treatment / Allergy Notes'**
  String get notesTitle;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mild redness with hair dye, allergic to fragrance, use sensitive formula next visit...'**
  String get notesHint;

  /// No description provided for @notesPresetAllergy.
  ///
  /// In en, this message translates to:
  /// **'Allergy reaction noted'**
  String get notesPresetAllergy;

  /// No description provided for @notesPresetSensitive.
  ///
  /// In en, this message translates to:
  /// **'Sensitive scalp / skin'**
  String get notesPresetSensitive;

  /// No description provided for @notesPresetAmmoniaFree.
  ///
  /// In en, this message translates to:
  /// **'Use ammonia-free formula'**
  String get notesPresetAmmoniaFree;

  /// No description provided for @notesPresetPatchTest.
  ///
  /// In en, this message translates to:
  /// **'Patch test required next visit'**
  String get notesPresetPatchTest;

  /// No description provided for @apptScheduledRefuse.
  ///
  /// In en, this message translates to:
  /// **'This appointment is scheduled for {date}. Please reschedule it to today before checking out.'**
  String apptScheduledRefuse(Object date);

  /// No description provided for @apptScheduledOn.
  ///
  /// In en, this message translates to:
  /// **'Scheduled ({date})'**
  String apptScheduledOn(Object date);

  /// No description provided for @calList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get calList;

  /// No description provided for @calCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calCalendar;

  /// No description provided for @calPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calPrevMonth;

  /// No description provided for @calNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calNextMonth;

  /// No description provided for @calToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calToday;

  /// No description provided for @calMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No appointments this month} =1{1 appointment this month} other{{count} appointments this month}}'**
  String calMonthTotal(num count);

  /// No description provided for @calCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no appointments} =1{1 appointment} other{{count} appointments}}'**
  String calCount(num count);

  /// No description provided for @calNoAppointments.
  ///
  /// In en, this message translates to:
  /// **'No appointments on this day.'**
  String get calNoAppointments;

  /// No description provided for @searchBy.
  ///
  /// In en, this message translates to:
  /// **'Search by'**
  String get searchBy;

  /// No description provided for @searchFieldAll.
  ///
  /// In en, this message translates to:
  /// **'All Fields'**
  String get searchFieldAll;

  /// No description provided for @searchFieldOrderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get searchFieldOrderId;

  /// No description provided for @searchFieldClient.
  ///
  /// In en, this message translates to:
  /// **'Client Name'**
  String get searchFieldClient;

  /// No description provided for @searchFieldService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get searchFieldService;

  /// No description provided for @searchFieldSpecialist.
  ///
  /// In en, this message translates to:
  /// **'Specialist'**
  String get searchFieldSpecialist;

  /// No description provided for @apptPrint.
  ///
  /// In en, this message translates to:
  /// **'Print / Share Bill'**
  String get apptPrint;

  /// No description provided for @customerSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get customerSortRecent;

  /// No description provided for @customerSortVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get customerSortVisits;

  /// No description provided for @customerSortSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get customerSortSpent;

  /// No description provided for @customerSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customerSortName;

  /// No description provided for @commonSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get commonSortBy;

  /// No description provided for @customerAlso.
  ///
  /// In en, this message translates to:
  /// **'Also: {names}'**
  String customerAlso(Object names);

  /// No description provided for @customerAlsoKnownAs.
  ///
  /// In en, this message translates to:
  /// **'Also saved as'**
  String get customerAlsoKnownAs;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search appointments, customers, orders…'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @searchQuickPages.
  ///
  /// In en, this message translates to:
  /// **'Quick pages'**
  String get searchQuickPages;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to search.'**
  String get searchMinChars;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\".'**
  String searchNoResults(Object query);

  /// No description provided for @dashLowStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Low stock alert'**
  String get dashLowStockTitle;

  /// No description provided for @dashLowStockBody.
  ///
  /// In en, this message translates to:
  /// **'{low} low · {out} out of stock. Tap to restock.'**
  String dashLowStockBody(Object low, Object out);

  /// Booking form: same staff, overlapping time (web rule).
  ///
  /// In en, this message translates to:
  /// **'{staff} already has a booking at {time} ({number}). Choose another time or staff member.'**
  String apptConflict(String staff, String time, String number);

  /// Login locked (too many attempts). {time} is a countdown like 4:09.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {time} minutes.'**
  String loginLockedMinutes(String time);

  /// Login locked, under one minute left.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} seconds.'**
  String loginLockedSeconds(String seconds);

  /// No description provided for @accountDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get accountDeleteButton;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your Salora POS login. You will be logged out and cannot log in again with this account. Enter your password to confirm.'**
  String get accountDeleteMessage;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeletePasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get accountDeletePasswordRequired;

  /// No description provided for @accountDeleteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account deletion is not available on the server yet. Please try again later.'**
  String get accountDeleteUnavailable;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Check your password and internet, then try again.'**
  String get accountDeleteFailed;

  /// No description provided for @accountDeleteDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get accountDeleteDone;

  /// No description provided for @rootWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooted phone'**
  String get rootWarningTitle;

  /// No description provided for @rootWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This phone is rooted. Your salon data may be less safe. The app will keep working.'**
  String get rootWarningMessage;

  /// No description provided for @rootWarningOk.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get rootWarningOk;

  /// No description provided for @busyPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Payment in progress. Please wait.'**
  String get busyPleaseWait;

  /// No description provided for @coQtyLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get coQtyLess;

  /// No description provided for @coQtyMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get coQtyMore;

  /// No description provided for @coQtyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from cart'**
  String get coQtyRemove;

  /// No description provided for @coOfflineSaleNote.
  ///
  /// In en, this message translates to:
  /// **'No internet. This bill will be saved on the phone and sent automatically when the internet is back.'**
  String get coOfflineSaleNote;

  /// No description provided for @coOfflineReceiptNote.
  ///
  /// In en, this message translates to:
  /// **'Offline bill {number}. It is sent to the server automatically when the internet is back.'**
  String coOfflineReceiptNote(String number);

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline bills'**
  String get syncTitle;

  /// No description provided for @syncButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 offline bill} other{{count} offline bills}}'**
  String syncButton(int count);

  /// No description provided for @syncWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing is waiting.} =1{1 bill is waiting to be sent.} other{{count} bills are waiting to be sent.}}'**
  String syncWaiting(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncRunning.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get syncRunning;

  /// No description provided for @syncNeedsInternet.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to send them.'**
  String get syncNeedsInternet;

  /// No description provided for @syncProblems.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get syncProblems;

  /// No description provided for @syncNoProblems.
  ///
  /// In en, this message translates to:
  /// **'No problems. Every bill reached the server or is waiting to be sent.'**
  String get syncNoProblems;

  /// No description provided for @syncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get syncStatusFailed;

  /// No description provided for @syncStatusCheck.
  ///
  /// In en, this message translates to:
  /// **'Check needed'**
  String get syncStatusCheck;

  /// No description provided for @syncStatusWarning.
  ///
  /// In en, this message translates to:
  /// **'Synced with a note'**
  String get syncStatusWarning;

  /// No description provided for @syncCheckHelp.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer in time. Look for this bill in the web app. If it is there, tap \"It is on the server\". If not, tap \"Send again\".'**
  String get syncCheckHelp;

  /// No description provided for @syncWarnStock.
  ///
  /// In en, this message translates to:
  /// **'Stock went below zero for a product in this bill. Please count the stock.'**
  String get syncWarnStock;

  /// No description provided for @syncWarnPrice.
  ///
  /// In en, this message translates to:
  /// **'The server total is different from what the customer paid (a price changed while offline).'**
  String get syncWarnPrice;

  /// No description provided for @syncSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get syncSendAgain;

  /// No description provided for @syncOnServer.
  ///
  /// In en, this message translates to:
  /// **'It is on the server'**
  String get syncOnServer;

  /// No description provided for @syncViewBill.
  ///
  /// In en, this message translates to:
  /// **'View bill'**
  String get syncViewBill;

  /// No description provided for @syncOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get syncOk;

  /// No description provided for @syncDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get syncDelete;

  /// No description provided for @syncDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this offline bill?'**
  String get syncDeleteTitle;

  /// No description provided for @syncDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The server never accepted bill {number}. It is removed from this phone for ever.'**
  String syncDeleteMessage(String number);

  /// No description provided for @syncServerNumber.
  ///
  /// In en, this message translates to:
  /// **'Server number: {number}'**
  String syncServerNumber(String number);

  /// No description provided for @logoutUnsyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills not sent yet'**
  String get logoutUnsyncedTitle;

  /// No description provided for @logoutUnsyncedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 offline bill is not on the server yet.} other{{count} offline bills are not on the server yet.}} They stay on this phone and are sent when you log in again.'**
  String logoutUnsyncedMessage(int count);

  /// No description provided for @logoutUnsyncedStaff.
  ///
  /// In en, this message translates to:
  /// **'Please sync first, or ask the owner.'**
  String get logoutUnsyncedStaff;

  /// No description provided for @logoutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Log out anyway'**
  String get logoutAnyway;

  /// No description provided for @offlineCannotDo.
  ///
  /// In en, this message translates to:
  /// **'No internet, so this cannot be done now.'**
  String get offlineCannotDo;

  /// No description provided for @customerSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on the phone. The customer is sent to the server when the internet is back.'**
  String get customerSavedOffline;

  /// No description provided for @refundButton.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refundButton;

  /// No description provided for @refundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund {number}'**
  String refundTitle(String number);

  /// No description provided for @refundItems.
  ///
  /// In en, this message translates to:
  /// **'What goes back?'**
  String get refundItems;

  /// No description provided for @refundReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get refundReason;

  /// No description provided for @refundReasonWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong item'**
  String get refundReasonWrong;

  /// No description provided for @refundReasonUnhappy.
  ///
  /// In en, this message translates to:
  /// **'Customer unhappy'**
  String get refundReasonUnhappy;

  /// No description provided for @refundReasonNotDone.
  ///
  /// In en, this message translates to:
  /// **'Service not done'**
  String get refundReasonNotDone;

  /// No description provided for @refundReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get refundReasonOther;

  /// No description provided for @refundReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Write the reason'**
  String get refundReasonHint;

  /// No description provided for @refundMethod.
  ///
  /// In en, this message translates to:
  /// **'Pay back by'**
  String get refundMethod;

  /// No description provided for @refundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund amount'**
  String get refundAmount;

  /// No description provided for @refundLeft.
  ///
  /// In en, this message translates to:
  /// **'Can still be refunded: {amount}'**
  String refundLeft(String amount);

  /// No description provided for @refundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Refund {amount}? This cannot be undone.'**
  String refundConfirm(String amount);

  /// No description provided for @refundDone.
  ///
  /// In en, this message translates to:
  /// **'Refund saved'**
  String get refundDone;

  /// No description provided for @refundTooOld.
  ///
  /// In en, this message translates to:
  /// **'Refunds are possible only within 7 days of the bill.'**
  String get refundTooOld;

  /// No description provided for @refundTooMuch.
  ///
  /// In en, this message translates to:
  /// **'That is more than what can still be refunded.'**
  String get refundTooMuch;

  /// No description provided for @refundNothing.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one item to refund.'**
  String get refundNothing;

  /// No description provided for @refundReasonMissing.
  ///
  /// In en, this message translates to:
  /// **'Please write the reason.'**
  String get refundReasonMissing;

  /// No description provided for @refundReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'REFUND'**
  String get refundReceiptTitle;

  /// No description provided for @refundOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original bill {number}'**
  String refundOriginal(String number);

  /// No description provided for @refundBy.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String refundBy(String name);

  /// No description provided for @refundHistory.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get refundHistory;

  /// No description provided for @syncOnServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this bill really on the server?'**
  String get syncOnServerTitle;

  /// No description provided for @syncOnServerMessage.
  ///
  /// In en, this message translates to:
  /// **'Only tap Yes if you found bill {number} ({amount}, {time}) in the web app. It will NOT be sent again.'**
  String syncOnServerMessage(String number, String amount, String time);

  /// No description provided for @syncYesOnServer.
  ///
  /// In en, this message translates to:
  /// **'Yes, it is there'**
  String get syncYesOnServer;

  /// No description provided for @printerTitle.
  ///
  /// In en, this message translates to:
  /// **'Printer'**
  String get printerTitle;

  /// No description provided for @printerSub.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth receipt printer (58 / 80 mm)'**
  String get printerSub;

  /// No description provided for @printerNone.
  ///
  /// In en, this message translates to:
  /// **'No printer chosen'**
  String get printerNone;

  /// No description provided for @printerChoose.
  ///
  /// In en, this message translates to:
  /// **'Paired printers'**
  String get printerChoose;

  /// No description provided for @printerPairHelp.
  ///
  /// In en, this message translates to:
  /// **'Pair the printer first in the phone\'s Bluetooth settings, then tap Refresh.'**
  String get printerPairHelp;

  /// No description provided for @printerNoPaired.
  ///
  /// In en, this message translates to:
  /// **'No paired Bluetooth devices found.'**
  String get printerNoPaired;

  /// No description provided for @printerRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get printerRefresh;

  /// No description provided for @printerPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper width'**
  String get printerPaper;

  /// No description provided for @printer58.
  ///
  /// In en, this message translates to:
  /// **'58 mm (small)'**
  String get printer58;

  /// No description provided for @printer80.
  ///
  /// In en, this message translates to:
  /// **'80 mm (wide)'**
  String get printer80;

  /// No description provided for @printerAutoPrint.
  ///
  /// In en, this message translates to:
  /// **'Print after every sale'**
  String get printerAutoPrint;

  /// No description provided for @printerCopies.
  ///
  /// In en, this message translates to:
  /// **'Copies'**
  String get printerCopies;

  /// No description provided for @printerAlwaysImage.
  ///
  /// In en, this message translates to:
  /// **'Always print as a picture'**
  String get printerAlwaysImage;

  /// No description provided for @printerAlwaysImageSub.
  ///
  /// In en, this message translates to:
  /// **'Turn on if English letters print wrong. Sinhala and Tamil always print as a picture.'**
  String get printerAlwaysImageSub;

  /// No description provided for @printerTest.
  ///
  /// In en, this message translates to:
  /// **'Test print'**
  String get printerTest;

  /// No description provided for @printerPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get printerPreview;

  /// No description provided for @printerTestText.
  ///
  /// In en, this message translates to:
  /// **'Test print. If you can read this, the printer works.'**
  String get printerTestText;

  /// No description provided for @printerPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Print preview'**
  String get printerPreviewTitle;

  /// No description provided for @printPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printPrint;

  /// No description provided for @printDone.
  ///
  /// In en, this message translates to:
  /// **'Sent to the printer'**
  String get printDone;

  /// No description provided for @printErrNoPrinter.
  ///
  /// In en, this message translates to:
  /// **'No printer chosen. Choose one in Settings > Printer.'**
  String get printErrNoPrinter;

  /// No description provided for @printErrPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow \"Nearby devices\" for Salora POS to print.'**
  String get printErrPermission;

  /// No description provided for @printErrBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth to print.'**
  String get printErrBluetoothOff;

  /// No description provided for @printErrConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the printer. Is it on and close by?'**
  String get printErrConnect;

  /// No description provided for @printErrWrite.
  ///
  /// In en, this message translates to:
  /// **'Printing stopped. Try again.'**
  String get printErrWrite;

  /// No description provided for @printRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get printRetry;

  /// No description provided for @pushAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Get alerts?'**
  String get pushAskTitle;

  /// No description provided for @pushAskMessage.
  ///
  /// In en, this message translates to:
  /// **'Salora POS can tell you about new appointments, new web orders and low stock, even when the app is closed. You can turn this off any time in the phone settings.'**
  String get pushAskMessage;

  /// No description provided for @pushAskAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow alerts'**
  String get pushAskAllow;

  /// No description provided for @pushAskLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushAskLater;

  /// No description provided for @pushChannelAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get pushChannelAppointments;

  /// No description provided for @pushChannelOrders.
  ///
  /// In en, this message translates to:
  /// **'Web orders'**
  String get pushChannelOrders;

  /// No description provided for @pushChannelStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get pushChannelStock;

  /// No description provided for @devTestCrash.
  ///
  /// In en, this message translates to:
  /// **'DEV: test crash report'**
  String get devTestCrash;

  /// No description provided for @devFirebaseOff.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not set up in this build (no google-services.json).'**
  String get devFirebaseOff;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
