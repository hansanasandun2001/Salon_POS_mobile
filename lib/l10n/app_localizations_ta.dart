// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'Salora POS';

  @override
  String get language => 'மொழி';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSinhala => 'සිංහල';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get retry => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get cancel => 'ரத்து செய்';

  @override
  String get save => 'சேமி';

  @override
  String get search => 'தேடு';

  @override
  String get offlineMessage => 'நீங்கள் ஆஃப்லைனில் உள்ளீர்கள்';

  @override
  String pendingBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஒத்திசைக்க $count பில்கள் காத்திருக்கின்றன',
      one: 'ஒத்திசைக்க 1 பில் காத்திருக்கிறது',
    );
    return '$_temp0';
  }

  @override
  String get errorGeneric => 'ஏதோ தவறு நடந்தது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorNetwork => 'இணைய இணைப்பு இல்லை.';

  @override
  String get emptyList => 'இன்னும் எதுவும் இல்லை';

  @override
  String get noAccessTitle => 'அணுகல் இல்லை';

  @override
  String get noAccessMessage =>
      'இந்தப் பக்கத்தைத் திறக்க உங்களுக்கு அனுமதி இல்லை. உரிமையாளரிடம் கேளுங்கள்.';

  @override
  String get posSalon => 'சலூன்';

  @override
  String get posRetail => 'சில்லறைக் கடை';

  @override
  String get posRestaurant => 'உணவகம்';

  @override
  String get posUnknown => 'பிற வணிகம்';

  @override
  String get comingSoon => 'விரைவில்';

  @override
  String get navDashboard => 'டாஷ்போர்டு';

  @override
  String get navAppointments => 'முன்பதிவுகள்';

  @override
  String get navCheckout => 'POS டெர்மினல்';

  @override
  String get navCustomers => 'வாடிக்கையாளர்கள்';

  @override
  String get navMore => 'மேலும்';

  @override
  String get loginTitle => 'உள்நுழைக';

  @override
  String get logout => 'வெளியேறு';

  @override
  String get profileName => 'பெயர்';

  @override
  String get profileBusiness => 'வணிகம்';

  @override
  String get loginEmail => 'மின்னஞ்சல்';

  @override
  String get loginPassword => 'கடவுச்சொல்';

  @override
  String get loginButton => 'உள்நுழைக';

  @override
  String get loginFieldRequired => 'இது தேவை';

  @override
  String get loginInvalidCredentials => 'மின்னஞ்சல் அல்லது கடவுச்சொல் தவறு';

  @override
  String get loginOffline => 'இணைய இணைப்பு இல்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get loginFailed => 'உள்நுழைய முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get loginWelcome => 'மீண்டும் வருக';

  @override
  String get loginSubtitle => 'உங்கள் சலூன் பணியிடத்தில் உள்நுழையுங்கள்.';

  @override
  String get loginShow => 'காட்டு';

  @override
  String get loginHide => 'மறை';

  @override
  String get loginForgot => 'கடவுச்சொல் மறந்துவிட்டதா?';

  @override
  String get loginCreateAccount => 'சலூன் கணக்கை உருவாக்கு';

  @override
  String get loginServerError => 'சேவையக சிக்கல். பின்னர் முயற்சிக்கவும்.';

  @override
  String get brandTagline => 'சலூன் விற்பனை முனையம்';

  @override
  String get languagePickerTitle => 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get languagePickerSubtitle =>
      'இதை பின்னர் உள்நுழைவு திரையில் மாற்றலாம்.';

  @override
  String get dashToday => 'இன்று';

  @override
  String get dashThisWeek => 'இந்த வாரம்';

  @override
  String get dashThisMonth => 'இந்த மாதம்';

  @override
  String get dashRevenue => 'வருவாய்';

  @override
  String get dashRevenueCaption => 'முடிந்த விற்பனையிலிருந்து';

  @override
  String get dashPayments => 'பெற்ற கட்டணங்கள்';

  @override
  String get dashAppointments => 'முன்பதிவுகள்';

  @override
  String get dashCancelled => 'ரத்து செய்யப்பட்டவை';

  @override
  String get dashBookingRate => 'முன்பதிவு விகிதம்';

  @override
  String get dashCustomers => 'வாடிக்கையாளர்கள்';

  @override
  String get dashSoldProducts => 'விற்ற பொருட்கள்';

  @override
  String get dashOrdersChart => 'சேவைகள் அடிப்படையிலான ஆர்டர்கள்';

  @override
  String get dashTopServices => 'சிறந்த சேவைகள்';

  @override
  String get dashTopProducts => 'சிறந்த பொருட்கள்';

  @override
  String get dashPaymentTypes => 'கட்டண வகைகள்';

  @override
  String get dashEmptyTitle => 'இன்னும் செயல்பாடு இல்லை';

  @override
  String get dashEmptyMessage =>
      'இந்தக் காலத்தின் விற்பனையும் முன்பதிவுகளும் இங்கே தெரியும்.';

  @override
  String get dashNoAccessTitle => 'காட்ட எதுவும் இல்லை';

  @override
  String get dashNoAccessMessage =>
      'உங்கள் கணக்கால் டாஷ்போர்டு எண்களைப் பார்க்க முடியாது. உரிமையாளரிடம் கேளுங்கள்.';

  @override
  String get dashProductOrdersChart => 'பொருட்கள் அடிப்படையிலான ஆர்டர்கள்';

  @override
  String get dashChoosePeriod => 'காலத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get dashSectionEmpty => 'இந்தக் காலத்திற்கு தரவு இல்லை';

  @override
  String get dashSectionError => 'இந்தப் பகுதியை ஏற்ற முடியவில்லை';

  @override
  String get dashThisYear => 'இந்த ஆண்டு';

  @override
  String get dashLast7Days => 'கடந்த 7 நாட்கள்';

  @override
  String get dashLast30Days => 'கடந்த 30 நாட்கள்';

  @override
  String get comingSoonMessage =>
      'இந்தத் திரை உருவாக்கப்பட்டு வருகிறது. விரைவில் புதுப்பிப்பில் வரும்.';

  @override
  String get navServices => 'சேவைகள்';

  @override
  String get navStaff => 'ஊழியர்கள்';

  @override
  String get navProducts => 'பொருட்கள்';

  @override
  String get navLedger => 'பேரேடு';

  @override
  String get navIncome => 'வருமானம்';

  @override
  String get navExpenses => 'செலவுகள்';

  @override
  String get navSettings => 'அமைப்புகள்';

  @override
  String get navPackages => 'தொகுப்புகள்';

  @override
  String get navPosTerminal => 'POS டெர்மினல்';

  @override
  String get navNotifications => 'அறிவிப்புகள்';

  @override
  String get navMenu => 'மெனு';

  @override
  String get navProfile => 'சுயவிவரம்';

  @override
  String get dashSummary => 'சுருக்கம்';

  @override
  String dashTotalCount(String count) {
    return 'மொத்த எண்ணிக்கை : $count';
  }

  @override
  String dashTotalBookings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முன்பதிவுகள்',
      one: '1 முன்பதிவு',
    );
    return 'மொத்தம்: $_temp0';
  }

  @override
  String dashTotalSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count விற்பனைகள்',
      one: '1 விற்பனை',
    );
    return 'மொத்தம்: $_temp0';
  }

  @override
  String get dashRingRate => 'முன்பதிவு விகிதம்';

  @override
  String get dashRingVsPrevious =>
      'முந்தைய காலத்துடன் ஒப்பீடு (100% = சமம் அல்லது அதிகம்)';
}
