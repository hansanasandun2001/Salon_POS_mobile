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
  String get fieldEmailInvalid => 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்';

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
  String get commonAdd => 'சேர்';

  @override
  String get commonEdit => 'திருத்து';

  @override
  String get commonDelete => 'நீக்கு';

  @override
  String get commonClose => 'மூடு';

  @override
  String get commonSaved => 'சேமிக்கப்பட்டது';

  @override
  String get commonDeleted => 'நீக்கப்பட்டது';

  @override
  String get commonActive => 'செயலில்';

  @override
  String get commonInactive => 'செயலற்றது';

  @override
  String get commonAll => 'அனைத்தும்';

  @override
  String get commonName => 'பெயர்';

  @override
  String get commonPhone => 'தொலைபேசி';

  @override
  String get commonEmail => 'மின்னஞ்சல்';

  @override
  String get commonNotes => 'குறிப்புகள்';

  @override
  String get commonDate => 'தேதி';

  @override
  String get commonTime => 'நேரம்';

  @override
  String get commonAmount => 'தொகை';

  @override
  String get commonTotal => 'மொத்தம்';

  @override
  String get commonStatus => 'நிலை';

  @override
  String get commonCategory => 'வகை';

  @override
  String get commonDescription => 'விவரம்';

  @override
  String get commonRequired => 'இது தேவை';

  @override
  String get commonInvalidNumber => 'சரியான எண்ணை உள்ளிடவும்';

  @override
  String get commonInvalidPhone => 'சரியான தொலைபேசி எண்ணை உள்ளிடவும்';

  @override
  String get commonNoResults => 'முடிவுகள் இல்லை';

  @override
  String get commonNoResultsMessage =>
      'வேறு தேடல் அல்லது வடிகட்டியை முயற்சிக்கவும்.';

  @override
  String get commonLoadMoreFailed =>
      'மேலும் ஏற்ற முடியவில்லை. மீண்டும் முயல தட்டவும்.';

  @override
  String get errorForbidden => 'இதற்கு உங்களுக்கு அனுமதி இல்லை.';

  @override
  String get errorSaveFailed => 'சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get needsInternet => 'இதற்கு இணையம் தேவை.';

  @override
  String get notAvailableTitle => 'இன்னும் கிடைக்கவில்லை';

  @override
  String get notAvailableMessage =>
      'சேவையகம் இதை இன்னும் ஆதரிக்கவில்லை. Backend குழுவுக்கு தெரிவிக்கப்பட்டுள்ளது.';

  @override
  String get confirmDeleteTitle => 'இதை நீக்கவா?';

  @override
  String get confirmDeleteMessage => 'இதை மீட்க முடியாது.';

  @override
  String get commonYes => 'ஆம்';

  @override
  String get commonOptional => 'விருப்பம்';

  @override
  String get customerAdd => 'வாடிக்கையாளரைச் சேர்';

  @override
  String get customerEdit => 'வாடிக்கையாளரைத் திருத்து';

  @override
  String get customerSearch => 'பெயர் அல்லது தொலைபேசியால் தேடு';

  @override
  String get customerGender => 'பாலினம்';

  @override
  String get genderFemale => 'பெண்';

  @override
  String get genderMale => 'ஆண்';

  @override
  String get genderOther => 'மற்றவை';

  @override
  String get genderPreferNot => 'சொல்ல விரும்பவில்லை';

  @override
  String get customerVisits => 'வருகைகள்';

  @override
  String get customerSpent => 'மொத்த செலவு';

  @override
  String get customerLastVisit => 'கடைசி வருகை';

  @override
  String get customerHistory => 'வருகை வரலாறு';

  @override
  String get customerNoHistory => 'இன்னும் வருகைகள் இல்லை';

  @override
  String get customerNone => 'இன்னும் வாடிக்கையாளர்கள் இல்லை';

  @override
  String get customerNoneMessage =>
      'முதல் வாடிக்கையாளரை உருவாக்க சேர் என்பதை தட்டவும்.';

  @override
  String get customerStatTotal => 'வாடிக்கையாளர்கள்';

  @override
  String get customerStatVisits => 'மொத்த வருகைகள்';

  @override
  String get customerStatRevenue => 'வருவாய்';

  @override
  String get customerStatAvg => 'சராசரி செலவு';

  @override
  String get customerDeleteMessage =>
      'இந்த வாடிக்கையாளர் பதிவை நீக்கவா? இதை மீட்க முடியாது.';

  @override
  String get serviceAdd => 'சேவையைச் சேர்';

  @override
  String get serviceEdit => 'சேவையைத் திருத்து';

  @override
  String get serviceSearch => 'சேவைகளைத் தேடு';

  @override
  String get serviceDuration => 'கால அளவு (நிமிடங்கள்)';

  @override
  String get servicePrice => 'விலை';

  @override
  String get serviceNone => 'இன்னும் சேவைகள் இல்லை';

  @override
  String get serviceNoneMessage =>
      'உங்கள் முதல் சேவையை உருவாக்க சேர் என்பதை தட்டவும்.';

  @override
  String get serviceDeleteMessage => 'இந்த சேவையை நீக்கவா?';

  @override
  String serviceMinutes(String n) {
    return '$n நிமி';
  }

  @override
  String get serviceStatTotal => 'சேவைகள்';

  @override
  String get serviceStatCategories => 'வகைகள்';

  @override
  String get serviceStatActive => 'செயலில்';

  @override
  String get serviceStatInactive => 'செயலற்றவை';

  @override
  String get categoryNone => 'வகை இல்லை';

  @override
  String get staffAdd => 'பணியாளரைச் சேர்';

  @override
  String get staffEdit => 'பணியாளரைத் திருத்து';

  @override
  String get staffSearch => 'பணியாளர்களைத் தேடு';

  @override
  String get staffRole => 'பங்கு';

  @override
  String get staffCommission => 'கமிஷன் (%)';

  @override
  String get staffCanPos => 'POS முனையத்தைப் பயன்படுத்தலாம்';

  @override
  String get staffPassword => 'கடவுச்சொல் (பணியாளர் உள்நுழைவு)';

  @override
  String get staffPasswordShort => 'குறைந்தது 8 எழுத்துகள்';

  @override
  String get staffNone => 'இன்னும் பணியாளர்கள் இல்லை';

  @override
  String get staffNoneMessage =>
      'முதல் பணியாளரை உருவாக்க சேர் என்பதை தட்டவும்.';

  @override
  String get staffDeleteMessage =>
      'அவர்களின் POS அணுகலும் நியமன அட்டவணையும் நிரந்தரமாக நீக்கப்படும்.';

  @override
  String get staffStatusOnLeave => 'விடுப்பில்';

  @override
  String get staffStatusBreak => 'இடைவேளையில்';

  @override
  String get staffBio => 'சுயவிவரம்';

  @override
  String get productAdd => 'பொருளைச் சேர்';

  @override
  String get productEdit => 'பொருளைத் திருத்து';

  @override
  String get productSearch => 'பொருட்களைத் தேடு';

  @override
  String get productSku => 'SKU';

  @override
  String get productBrand => 'பிராண்ட்';

  @override
  String get productCost => 'செலவு விலை';

  @override
  String get productSelling => 'விற்பனை விலை';

  @override
  String get productStock => 'இருப்பு';

  @override
  String get productLowLevel => 'குறைந்த இருப்பு நிலை';

  @override
  String get productSupplier => 'விநியோகஸ்தர்';

  @override
  String get productNone => 'இன்னும் பொருட்கள் இல்லை';

  @override
  String get productNoneMessage =>
      'உங்கள் முதல் பொருளை உருவாக்க சேர் என்பதை தட்டவும்.';

  @override
  String get productDeleteMessage => 'இந்த பொருளை நீக்கவா?';

  @override
  String get productInStock => 'இருப்பில் உள்ளது';

  @override
  String get productLowStock => 'குறைந்த இருப்பு';

  @override
  String get productOutOfStock => 'இருப்பு இல்லை';

  @override
  String get productStockIn => 'இருப்பு சேர்';

  @override
  String get productAdjust => 'இருப்பை சரிசெய்';

  @override
  String get productQuantity => 'அளவு';

  @override
  String get productReason => 'காரணம்';

  @override
  String get productDamaged => 'சேதமடைந்தது';

  @override
  String get productLost => 'இழந்தது';

  @override
  String get productCorrection => 'திருத்தம்';

  @override
  String productStockUnits(String n) {
    return 'இருப்பு $n';
  }

  @override
  String get productMovements => 'இருப்பு வரலாறு';

  @override
  String get productNoMovements => 'இன்னும் இருப்பு மாற்றங்கள் இல்லை';

  @override
  String get navTransactions => 'பரிவர்த்தனைகள்';

  @override
  String get ledgerSearch => 'தேடு';

  @override
  String get ledgerDateRange => 'தேதி வரம்பு';

  @override
  String get ledgerClearDates => 'தேதிகளை அழி';

  @override
  String get incomeTotal => 'மொத்த வருமானம்';

  @override
  String get incomeService => 'சேவை வருமானம்';

  @override
  String get incomeProduct => 'பொருள் வருமானம்';

  @override
  String get incomeNone => 'வருமானப் பதிவுகள் இல்லை';

  @override
  String get expenseTotal => 'மொத்த செலவுகள்';

  @override
  String get expenseThisMonth => 'இந்த மாதம்';

  @override
  String get expenseCategoryCount => 'வகைகள்';

  @override
  String get expenseNone => 'இன்னும் செலவுகள் இல்லை';

  @override
  String get expenseNoneMessage => 'செலவைப் பதிவு செய்ய சேர் என்பதை தட்டவும்.';

  @override
  String get expenseAdd => 'செலவைச் சேர்';

  @override
  String get expenseEdit => 'செலவைத் திருத்து';

  @override
  String get expenseTitleField => 'தலைப்பு';

  @override
  String get expensePayment => 'கட்டண முறை';

  @override
  String get expenseDeleteMessage => 'இந்த செலவை நீக்கவா?';

  @override
  String get txCount => 'பரிவர்த்தனைகள்';

  @override
  String get txReceived => 'பெறப்பட்டது';

  @override
  String get txRefunded => 'திரும்பக் கொடுக்கப்பட்டது';

  @override
  String get txNone => 'பரிவர்த்தனைகள் இல்லை';

  @override
  String get txPayment => 'கட்டணம்';

  @override
  String get txRefund => 'பணத்திருப்பம்';

  @override
  String get txSuccessful => 'வெற்றி';

  @override
  String get txFailed => 'தோல்வி';

  @override
  String get payCash => 'பணம்';

  @override
  String get payCard => 'அட்டை';

  @override
  String get payBank => 'வங்கி பரிமாற்றம்';

  @override
  String get payDigital => 'டிஜிட்டல் / QR';

  @override
  String get typeService => 'சேவை';

  @override
  String get typeProduct => 'பொருள்';
}
