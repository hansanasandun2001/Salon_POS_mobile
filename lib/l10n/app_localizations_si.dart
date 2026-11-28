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
  String get navDashboard => 'Dashboard';

  @override
  String get navAppointments => 'හමුවීම්';

  @override
  String get navCheckout => 'බිල්පත';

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
}
