// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Sinhala Sinhalese (`si`).
class AppLocalizationsSi extends AppLocalizations {
  AppLocalizationsSi([String locale = 'si']) : super(locale);

  @override
  String get appName => 'Salora POS';

  @override
  String get language => 'භාෂාව';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSinhala => 'සිංහල';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get retry => 'නැවත උත්සාහ කරන්න';

  @override
  String get cancel => 'අවලංගු කරන්න';

  @override
  String get save => 'සුරකින්න';

  @override
  String get search => 'සොයන්න';

  @override
  String get offlineMessage => 'ඔබ අන්තර්ජාලයෙන් බැහැරයි';

  @override
  String pendingBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'සමමුහුර්ත කිරීමට බිල්පත් $countක් බලා සිටී',
      one: 'සමමුහුර්ත කිරීමට බිල්පත් 1ක් බලා සිටී',
    );
    return '$_temp0';
  }

  @override
  String get errorGeneric => 'යම් දෝෂයක් සිදු විය. කරුණාකර නැවත උත්සාහ කරන්න.';

  @override
  String get errorNetwork => 'අන්තර්ජාල සම්බන්ධතාවක් නැත.';

  @override
  String get emptyList => 'තවම කිසිවක් නැත';

  @override
  String get noAccessTitle => 'ප්‍රවේශය නැත';

  @override
  String get noAccessMessage =>
      'මෙම පිටුව විවෘත කිරීමට ඔබට අවසරයක් නැත. හිමිකරුගෙන් විමසන්න.';

  @override
  String get posSalon => 'සැලූන්';

  @override
  String get posRetail => 'සිල්ලර කඩය';

  @override
  String get posRestaurant => 'අවන්හල';

  @override
  String get posUnknown => 'වෙනත් ව්‍යාපාරය';

  @override
  String get comingSoon => 'ළඟදීම';

  @override
  String get navDashboard => 'උපකරණ පුවරුව';

  @override
  String get navAppointments => 'හමුවීම්';

  @override
  String get navCheckout => 'POS ටර්මිනලය';

  @override
  String get navCustomers => 'පාරිභෝගිකයින්';

  @override
  String get navMore => 'තවත්';

  @override
  String get loginTitle => 'පිවිසෙන්න';

  @override
  String get logout => 'ඉවත් වන්න';

  @override
  String get profileName => 'නම';

  @override
  String get profileBusiness => 'ව්‍යාපාරය';

  @override
  String get loginEmail => 'ඊමේල්';

  @override
  String get loginPassword => 'මුරපදය';

  @override
  String get loginButton => 'පිවිසෙන්න';

  @override
  String get loginFieldRequired => 'මෙය අනිවාර්යයි';

  @override
  String get loginInvalidCredentials => 'ඊමේල් හෝ මුරපදය වැරදියි';

  @override
  String get loginOffline => 'අන්තර්ජාල සම්බන්ධතාවයක් නැත. නැවත උත්සාහ කරන්න.';

  @override
  String get loginFailed => 'පිවිසීමට නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get loginWelcome => 'නැවත සාදරයෙන් පිළිගනිමු';

  @override
  String get loginSubtitle => 'ඔබේ සැලෝන් වැඩබිමට පිවිසෙන්න.';

  @override
  String get loginShow => 'පෙන්වන්න';

  @override
  String get loginHide => 'සඟවන්න';

  @override
  String get loginForgot => 'මුරපදය අමතකද?';

  @override
  String get loginCreateAccount => 'සැලෝන් ගිණුමක් සාදන්න';

  @override
  String get loginServerError => 'සේවාදායකයේ ගැටලුවකි. පසුව නැවත උත්සාහ කරන්න.';

  @override
  String get brandTagline => 'සැලෝන් විකුණුම් පද්ධතිය';

  @override
  String get languagePickerTitle => 'ඔබේ භාෂාව තෝරන්න';

  @override
  String get languagePickerSubtitle =>
      'මෙය පසුව පිවිසුම් තිරයෙන් වෙනස් කළ හැක.';

  @override
  String get dashToday => 'අද';

  @override
  String get dashThisWeek => 'මේ සතිය';

  @override
  String get dashThisMonth => 'මේ මාසය';

  @override
  String get dashRevenue => 'ආදායම';

  @override
  String get dashRevenueCaption => 'සම්පූර්ණ කළ විකුණුම් වලින්';

  @override
  String get dashPayments => 'ලැබූ ගෙවීම්';

  @override
  String get dashAppointments => 'හමුවීම්';

  @override
  String get dashCancelled => 'අවලංගු කළ';

  @override
  String get dashBookingRate => 'වෙන්කිරීම් අනුපාතය';

  @override
  String get dashCustomers => 'පාරිභෝගිකයින්';

  @override
  String get dashSoldProducts => 'විකුණූ භාණ්ඩ';

  @override
  String get dashOrdersChart => 'සේවා අනුව ඇණවුම්';

  @override
  String get dashTopServices => 'ජනප්‍රිය සේවා';

  @override
  String get dashTopProducts => 'ජනප්‍රිය භාණ්ඩ';

  @override
  String get dashPaymentTypes => 'ගෙවීම් වර්ග';

  @override
  String get dashEmptyTitle => 'තවම ක්‍රියාකාරකමක් නැත';

  @override
  String get dashEmptyMessage =>
      'මෙම කාලයේ විකුණුම් සහ වෙන්කිරීම් මෙහි පෙන්වයි.';

  @override
  String get dashNoAccessTitle => 'පෙන්වීමට කිසිවක් නැත';

  @override
  String get dashNoAccessMessage =>
      'ඔබේ ගිණුමට උපකරණ පුවරුවේ සංඛ්‍යා බැලිය නොහැක. හිමිකරුගෙන් විමසන්න.';

  @override
  String get dashProductOrdersChart => 'භාණ්ඩ අනුව ඇණවුම්';

  @override
  String get dashChoosePeriod => 'කාල සීමාව තෝරන්න';

  @override
  String get dashSectionEmpty => 'මෙම කාලයට දත්ත නැත';

  @override
  String get dashSectionError => 'මෙම කොටස පූරණය කළ නොහැක';

  @override
  String get dashThisYear => 'මේ වසර';

  @override
  String get dashLast7Days => 'පසුගිය දින 7';

  @override
  String get dashLast30Days => 'පසුගිය දින 30';

  @override
  String get comingSoonMessage =>
      'මෙම තිරය සකස් කරමින් පවතී. ඉක්මනින් යාවත්කාලීනයකින් ලැබෙනු ඇත.';

  @override
  String get navServices => 'සේවා';

  @override
  String get navStaff => 'කාර්ය මණ්ඩලය';

  @override
  String get navProducts => 'භාණ්ඩ';

  @override
  String get navLedger => 'ලෙජරය';

  @override
  String get navIncome => 'ආදායම';

  @override
  String get navExpenses => 'වියදම්';

  @override
  String get navSettings => 'සැකසුම්';

  @override
  String get navPackages => 'පැකේජ';

  @override
  String get navPosTerminal => 'POS ටර්මිනලය';

  @override
  String get navNotifications => 'දැනුම්දීම්';

  @override
  String get navMenu => 'මෙනුව';

  @override
  String get navProfile => 'පැතිකඩ';

  @override
  String get dashSummary => 'සාරාංශය';

  @override
  String dashTotalCount(String count) {
    return 'මුළු ගණන : $count';
  }

  @override
  String dashTotalBookings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'හමුවීම් $count',
    );
    return 'මුළු: $_temp0';
  }

  @override
  String dashTotalSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'විකුණුම් $count',
    );
    return 'මුළු: $_temp0';
  }

  @override
  String get dashRingRate => 'හමුවීම් අනුපාතය';

  @override
  String get dashRingVsPrevious => 'පෙර කාලය සමග සැසඳීම (100% = සමාන හෝ වැඩි)';
}
