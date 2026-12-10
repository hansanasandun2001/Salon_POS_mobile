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
  String get languagePickerSubtitle => 'இதை பின்னர் Settings இல் மாற்றலாம்.';

  @override
  String get dashToday => 'இன்று';

  @override
  String get dashThisWeek => 'இந்த வாரம்';

  @override
  String get dashThisMonth => 'இந்த மாதம்';

  @override
  String get dashRevenue => 'வருவாய்';

  @override
  String get dashAppointments => 'முன்பதிவுகள்';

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
  String get dashChangeNew => 'புதியது';

  @override
  String get dashVsYesterday => 'நேற்றை விட';

  @override
  String get dashVsLastWeek => 'கடந்த வாரத்தை விட';

  @override
  String get dashVsLastMonth => 'கடந்த மாதத்தை விட';

  @override
  String get dashVsLastYear => 'கடந்த ஆண்டை விட';

  @override
  String get dashVsPrev7Days => 'முந்தைய 7 நாட்களை விட';

  @override
  String get dashVsPrev30Days => 'முந்தைய 30 நாட்களை விட';

  @override
  String get commonAdd => 'சேர்';

  @override
  String get commonEdit => 'திருத்து';

  @override
  String get commonDelete => 'நீக்கு';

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
  String get confirmDeleteTitle => 'இதை நீக்கவா?';

  @override
  String get confirmDeleteMessage => 'இதை மீட்க முடியாது.';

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
  String get serviceStatTotal => 'மொத்த சேவைகள்';

  @override
  String get serviceStatCategories => 'வகைகள்';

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
  String get staffPasswordShort => 'குறைந்தது 6 எழுத்துகள்';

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

  @override
  String get apptAdd => 'புதிய நியமனம்';

  @override
  String get apptEdit => 'நியமனத்தைத் திருத்து';

  @override
  String get apptSearch => 'வாடிக்கையாளர், தொலைபேசி அல்லது எண்ணால் தேடு';

  @override
  String get apptNone => 'நியமனங்கள் இல்லை';

  @override
  String get apptNoneMessage =>
      'வேறு நாள் அல்லது நிலையை முயற்சிக்கவும், அல்லது புதியதை பதிவு செய்யவும்.';

  @override
  String get apptStatusOpen => 'நிலுவையில்';

  @override
  String get apptStatusApproved => 'உறுதிப்படுத்தப்பட்டது';

  @override
  String get apptStatusInProgress => 'நடைபெறுகிறது';

  @override
  String get apptStatusDone => 'முடிந்தது';

  @override
  String get apptStatusCancelled => 'ரத்து செய்யப்பட்டது';

  @override
  String get apptApprove => 'ஒப்புதல்';

  @override
  String get apptStart => 'சேவையைத் தொடங்கு';

  @override
  String get apptComplete => 'முடிந்ததாகக் குறி';

  @override
  String get apptNeedsPayment => 'முதலில் செக்அவுட் மூலம் பணம் பெறவும்.';

  @override
  String get apptCancel => 'நியமனத்தை ரத்து செய்';

  @override
  String get apptCancelReason => 'காரணம் (விருப்பம்)';

  @override
  String get apptCancelConfirm => 'இந்த நியமனத்தை ரத்து செய்யவா?';

  @override
  String get apptKeep => 'வைத்திரு';

  @override
  String get apptCheckout => 'செக்அவுட்';

  @override
  String get apptServices => 'சேவைகள்';

  @override
  String get apptSelectServices => 'சேவைகளைத் தேர்ந்தெடு';

  @override
  String get apptNeedService => 'குறைந்தது ஒரு சேவையைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get apptStaff => 'பணியாளர்';

  @override
  String get apptAnyStaff => 'யாரும்';

  @override
  String get apptDuration => 'கால அளவு';

  @override
  String get apptTotal => 'மொத்தம்';

  @override
  String get apptAnyDay => 'அனைத்து நாட்கள்';

  @override
  String get apptPickDay => 'நாளைத் தேர்ந்தெடு';

  @override
  String get apptListLoadFailed =>
      'சேவை அல்லது பணியாளர் பட்டியலை ஏற்ற முடியவில்லை.';

  @override
  String get coIncludeAppt => 'நியமன சேவைகளைச் சேர்';

  @override
  String get coSubtotal => 'கூட்டுத்தொகை';

  @override
  String get coDiscount => 'தள்ளுபடி (ரூ.)';

  @override
  String get coDiscountTooBig =>
      'தள்ளுபடி கூட்டுத்தொகையை விட அதிகமாக இருக்கக்கூடாது.';

  @override
  String get coGrandTotal => 'மொத்தத் தொகை';

  @override
  String get coPaidAmount => 'செலுத்திய தொகை';

  @override
  String get coBalance => 'நிலுவைத் தொகை';

  @override
  String get coChange => 'திருப்பித் தர வேண்டிய மீதி';

  @override
  String get coComplete => 'செக்அவுட் முடிக்கவும்';

  @override
  String get coFullRequired => 'முடிக்க முழு கட்டணம் தேவை.';

  @override
  String get coOnlineOnly =>
      'இந்த விற்பனைக்கு இணையம் தேவை (இணைய ஆர்டர்கள், வங்கி அல்லது டிஜிட்டல் கட்டணம்). பணம் மற்றும் அட்டை விற்பனை ஆஃப்லைனில் வேலை செய்யும்.';

  @override
  String get coOutOfStock => 'இருப்பு இல்லை';

  @override
  String coOnlyUnits(String n) {
    return '$n அலகுகள் மட்டுமே உள்ளன';
  }

  @override
  String get coReceipt => 'ரசீது';

  @override
  String get coInvoiceNumber => 'விலைப்பட்டியல்';

  @override
  String get coPaidStatus => 'செலுத்தப்பட்டது';

  @override
  String get coPartialStatus => 'பகுதி செலுத்தப்பட்டது';

  @override
  String get coUnpaidStatus => 'செலுத்தப்படவில்லை';

  @override
  String get coShare => 'பகிர்';

  @override
  String get coWhatsApp => 'WhatsApp இல் அனுப்பு';

  @override
  String get coNewSale => 'புதிய விற்பனை';

  @override
  String get coDone => 'முடிந்தது';

  @override
  String get coPickEmpty => 'தேர்ந்தெடுக்க எதுவும் இல்லை.';

  @override
  String get profileEmail => 'மின்னஞ்சல்';

  @override
  String get profileRole => 'பங்கு';

  @override
  String get profileBusinesses => 'எனது வணிகங்கள்';

  @override
  String get profileCurrent => 'தற்போதைய';

  @override
  String get profileSwitchTitle => 'வணிகத்தை மாற்றவா?';

  @override
  String profileSwitchMessage(String name) {
    return 'நீங்கள் $name இன் தரவைப் பார்ப்பீர்கள்.';
  }

  @override
  String get profileSwitch => 'மாற்று';

  @override
  String get profileLogoutConfirm => 'இந்த தொலைபேசியிலிருந்து வெளியேறவா?';

  @override
  String get profileLoadFailed => 'உங்கள் சுயவிவரத்தை ஏற்ற முடியவில்லை.';

  @override
  String get notifTitle => 'அறிவிப்புகள்';

  @override
  String get notifNone => 'அறிவிப்புகள் இல்லை';

  @override
  String get notifNoneMessage => 'அனைத்தையும் பார்த்துவிட்டீர்கள்.';

  @override
  String get notifMarkAll => 'அனைத்தையும் படித்ததாகக் குறி';

  @override
  String get packagesTitle => 'தொகுப்புகள்';

  @override
  String get packagesCurrent => 'உங்கள் திட்டம்';

  @override
  String get packagesMonthly => 'மாதாந்திரம்';

  @override
  String get packagesYearly => 'ஆண்டு';

  @override
  String get packagesPerMonth => 'மாதத்திற்கு';

  @override
  String get packagesPerYear => 'ஆண்டுக்கு';

  @override
  String get packagesPopular => 'பிரபலமானது';

  @override
  String get packagesRequest => 'மேம்படுத்தக் கோரு';

  @override
  String get packagesRequestSent =>
      'கோரிக்கை அனுப்பப்பட்டது. நாங்கள் தொடர்பு கொள்வோம்.';

  @override
  String get packagesNone => 'திட்டங்கள் இல்லை';

  @override
  String get packagesNotes => 'எங்களுக்கான குறிப்பு (விருப்பம்)';

  @override
  String get settingsGeneral => 'பொது அமைப்புகள்';

  @override
  String get settingsGeneralSub =>
      'சலூன் சுயவிவரம், இயக்க நேரம், நாணயம், வரி விகிதம் மற்றும் பிராந்திய வடிவம்.';

  @override
  String get settingsCategories => 'வகை அமைப்புகள்';

  @override
  String get settingsCategoriesSub =>
      'பொருள் மற்றும் சேவை வகைகளை நிர்வகிக்கவும்.';

  @override
  String get settingsReferrals => 'பரிந்துரைகள் & வெகுமதிகள்';

  @override
  String get settingsReferralsSub =>
      'உங்கள் பரிந்துரைக் குறியீட்டைப் பகிர்ந்து, மற்ற சலூன்களை அழைத்து இலவச மாதச் சந்தாக்களைப் பெறுங்கள்.';

  @override
  String get settingsSalonName => 'சலூன் வணிகப் பெயர்';

  @override
  String get settingsAddress => 'முகவரி / கிளை';

  @override
  String get settingsTaxRate => 'சேவை வரி (%)';

  @override
  String get settingsTaxNote =>
      'சேமிக்கப்படும், ஆனால் POS Terminal இல் வரி சேர்க்கப்படாது (வலைத்தளம் போல).';

  @override
  String get settingsOpening => 'வழக்கமான திறக்கும் நேரம்';

  @override
  String get settingsClosing => 'வழக்கமான மூடும் நேரம்';

  @override
  String get categoriesService => 'சேவை வகைகள்';

  @override
  String get categoriesProduct => 'பொருள் வகைகள்';

  @override
  String get categoriesExpense => 'செலவு வகைகள்';

  @override
  String get categoryAdd => 'வகையைச் சேர்';

  @override
  String get categoryEdit => 'வகையைத் திருத்து';

  @override
  String get categoryLabel => 'வகைப் பெயர்';

  @override
  String get categoryNoneYet => 'இன்னும் வகைகள் இல்லை';

  @override
  String get referralCode => 'உங்கள் பரிந்துரைக் குறியீடு';

  @override
  String get coPickApptTitle => 'திறந்த முன்பதிவுகள்';

  @override
  String get coNoOpenAppts => 'பணம் செலுத்த காத்திருக்கும் முன்பதிவுகள் இல்லை.';

  @override
  String get coClearAppt => 'முன்பதிவை நீக்கு';

  @override
  String get settingsBusinessHours => 'வணிக நேரம்';

  @override
  String get settingsClosed => 'மூடப்பட்டுள்ளது';

  @override
  String get settingsCurrency => 'நாணயம்';

  @override
  String get settingsTimeZone => 'நேர மண்டலம்';

  @override
  String get servicePopular => 'பிரபலமான';

  @override
  String customerVisitCount(int n) {
    return '$n வருகைகள்';
  }

  @override
  String get apptStatToday => 'இன்று';

  @override
  String get apptStatTotal => 'மொத்தம்';

  @override
  String get apptStatUpcoming => 'வரவிருக்கும்';

  @override
  String get apptStatCancelled => 'ரத்து';

  @override
  String get productStatTotal => 'மொத்த பொருட்கள்';

  @override
  String get productStatActive => 'செயலில்';

  @override
  String get productStatLow => 'குறைந்த இருப்பு';

  @override
  String get productStatOut => 'இருப்பு இல்லை';

  @override
  String notifTabAll(String n) {
    return 'அனைத்தும் ($n)';
  }

  @override
  String notifTabUnread(String n) {
    return 'படிக்காதவை ($n)';
  }

  @override
  String get notifNoUnread => 'படிக்காத அறிவிப்புகள் இல்லை';

  @override
  String get settingsSharedWeb => 'பகிரப்பட்ட இணையதளம்';

  @override
  String get settingsSharedWebSub =>
      'பொது சலூன் முன்பதிவு இணையதளம், slug, தீம், முன்பதிவு விதிகள் மற்றும் SEO.';

  @override
  String get sharedWebPublished => 'வெளியிடப்பட்டது';

  @override
  String get sharedWebDraft => 'வெளியிடவில்லை';

  @override
  String get sharedWebLinkCopied => 'இணைப்பு நகலெடுக்கப்பட்டது';

  @override
  String get pressBackAgainToExit =>
      'வெளியேற மீண்டும் பின் பொத்தானை அழுத்தவும்';

  @override
  String get serverSlowWait =>
      'சேவையகம் மெதுவாக உள்ளது, தயவுசெய்து காத்திருக்கவும்…';

  @override
  String get sharedWebStoreLink => 'பொது கடை இணைப்பு';

  @override
  String get sharedWebCopyLink => 'இணைப்பை நகலெடு';

  @override
  String get sharedWebLinkDraftHint =>
      'பக்கத்தை வெளியிட்ட பிறகு இந்த இணைப்பு செயல்படும்.';

  @override
  String get sharedWebPublish => 'வெளியிடு';

  @override
  String get sharedWebUnpublish => 'வெளியீட்டை நிறுத்து';

  @override
  String get sharedWebShow => 'பக்கத்தில் காட்டு';

  @override
  String get sharedWebShowPrices => 'விலைகளை காட்டு';

  @override
  String get sharedWebOnlineBooking => 'ஆன்லைன் முன்பதிவு அனுமதி';

  @override
  String get sharedWebNeedsApproval => 'முன்பதிவுக்கு ஒப்புதல் தேவை';

  @override
  String get sharedWebDescription => 'விளக்கம்';

  @override
  String get coTabProducts => 'பொருட்கள்';

  @override
  String get coTabServices => 'சேவைகள்';

  @override
  String get packagesSwitch => 'இந்த திட்டத்திற்கு மாறு';

  @override
  String get bioOfferTitle => 'பயோமெட்ரிக் உள்நுழைவை இயக்கவா?';

  @override
  String get bioOfferMessage =>
      'அடுத்த முறை கைரேகை அல்லது முகம் மூலம் செயலியைத் திறக்கலாம். உங்கள் கடவுச்சொல் இந்த ஃபோனில் சேமிக்கப்படாது.';

  @override
  String get bioEnable => 'இயக்கு';

  @override
  String get bioNotNow => 'இப்போது வேண்டாம்';

  @override
  String get bioSwitchTitle => 'பயோமெட்ரிக் உள்நுழைவு';

  @override
  String get bioSwitchSub => 'கைரேகை அல்லது முகம் மூலம் திறக்கவும்';

  @override
  String get bioReasonEnable => 'பயோமெட்ரிக் உள்நுழைவை இயக்க உறுதிப்படுத்தவும்';

  @override
  String get bioReasonUnlock => 'Salora POS ஐத் திறக்கவும்';

  @override
  String get unlockTitle => 'செயலி பூட்டப்பட்டுள்ளது';

  @override
  String get unlockSubtitle => 'தொடர கைரேகை அல்லது முகத்தைப் பயன்படுத்தவும்';

  @override
  String get unlockFailed => 'சரிபார்க்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get unlockButton => 'திற';

  @override
  String get unlockUsePassword => 'கடவுச்சொல்லைப் பயன்படுத்து';

  @override
  String get coSharePdf => 'PDF பகிர்';

  @override
  String get coCategoryAll => 'அனைத்தும்';

  @override
  String get coCashFull => 'முழு தொகை - Cash';

  @override
  String get coCardFull => 'முழு தொகை - Card';

  @override
  String get errScreenTitle => 'இந்தப் பகுதியைக் காட்ட முடியவில்லை';

  @override
  String get errScreenBody =>
      'ஏதோ தவறு நடந்தது. திரும்பிச் சென்று மீண்டும் முயலவும்.';

  @override
  String get limitStaff => 'பணியாளர் வரம்பு';

  @override
  String get limitServices => 'சேவைகள்';

  @override
  String get limitProducts => 'பொருட்கள்';

  @override
  String get planLockedTitle => 'தொகுப்பை மேம்படுத்த வேண்டும்';

  @override
  String get planLockedBody => 'உங்கள் தற்போதைய தொகுப்பில் இந்த வசதி இல்லை.';

  @override
  String get planUpgradeButton => 'தொகுப்பை மேம்படுத்து';

  @override
  String get settingsStaff => 'பணியாளர் அமைப்புகள்';

  @override
  String get settingsStaffSub =>
      'பணியாளர் பங்கு அனுமதிகள், POS அணுகல், உள்நுழைவு கொள்கைகள் மற்றும் ஷிப்ட் விதிகள்.';

  @override
  String get settingsLayout => 'தளவமைப்பு அமைப்புகள்';

  @override
  String get settingsLayoutSub =>
      'POS ரசீது வார்ப்புருக்கள், விலைப்பட்டியல் பிராண்டிங் மற்றும் அச்சு அமைப்புகள்.';

  @override
  String get settingsNotifications => 'அறிவிப்பு அமைப்புகள்';

  @override
  String get settingsNotificationsSub =>
      'SMS நினைவூட்டல்கள், முன்பதிவு உறுதிப்படுத்தல்கள், வாடிக்கையாளர் எச்சரிக்கைகள் மற்றும் மின்னஞ்சல்.';

  @override
  String get settingsSecurity => 'பாதுகாப்பு';

  @override
  String get settingsSecuritySub =>
      'இந்த தொலைபேசியில் biometric login மற்றும் தானியங்கி பூட்டு நேரம்.';

  @override
  String get settingsResetDefaults => 'இயல்புநிலைக்கு மீட்டமை';

  @override
  String get settingsResetConfirm =>
      'இந்த அமைப்புகளை இயல்புநிலைக்கு மீட்டமைக்கவா? தற்போதைய மதிப்புகள் மாற்றப்படும்.';

  @override
  String get layoutSave => 'தளவமைப்பைச் சேமி';

  @override
  String get layoutTemplate => 'விலைப்பட்டியல் வார்ப்புரு';

  @override
  String get templateModern => 'நவீனம்';

  @override
  String get templateThermal => 'தெர்மல்';

  @override
  String get templateLuxury => 'ஆடம்பரம்';

  @override
  String get layoutCompact => 'சுருக்கமான வரிசைகள்';

  @override
  String get layoutShowLogo => 'விலைப்பட்டியலின் மேல் சலூன் லோகோவை அச்சிடு';

  @override
  String get layoutShowStylist =>
      'ரசீதில் ஒதுக்கப்பட்ட ஸ்டைலிஸ்ட் பெயரைக் காட்டு';

  @override
  String get layoutShowDuration => 'ரசீது உருப்படிகளில் கால அளவைக் காட்டு';

  @override
  String get layoutHeader => 'ரசீது மேல் குறிப்பு';

  @override
  String get layoutFooter => 'ரசீது அடிக்குறிப்பு / சமூக ஊடகம்';

  @override
  String get nsSave => 'அறிவிப்பு அமைப்புகளைச் சேமி';

  @override
  String get nsInAppSection => 'பயன்பாட்டு அறிவிப்புகள்';

  @override
  String get nsInAppAppointments => 'முன்பதிவுகள்';

  @override
  String get nsInAppLowStock => 'குறைந்த இருப்பு';

  @override
  String get nsInAppPayments => 'கொடுப்பனவுகள்';

  @override
  String get nsCustomerSection => 'வாடிக்கையாளர் செய்திகள்';

  @override
  String get nsBookingSms => 'முன்பதிவு உறுதிப்படுத்தல் SMS அனுப்பு';

  @override
  String get nsReminderSms => 'நினைவூட்டல் SMS அனுப்பு';

  @override
  String get nsReminderTiming => 'நினைவூட்டல் நேரம்';

  @override
  String nsHoursBefore(int h) {
    return '$h மணி நேரம் முன்பு';
  }

  @override
  String get nsWhatsapp => 'WhatsApp நேரடி பகிர்வு இணைப்புகளை இயக்கு';

  @override
  String get nsEmailSection => 'மின்னஞ்சல்';

  @override
  String get nsLowStockEmail => 'குறைந்த இருப்பு மின்னஞ்சல் எச்சரிக்கைகள்';

  @override
  String get nsManagerEmail => 'மேலாளர் அறிவிப்பு மின்னஞ்சல்';

  @override
  String get ssRoles => 'பணியாளர் பங்குகள்';

  @override
  String get ssMatrix => 'அனுமதி அணி';

  @override
  String get ssPolicies => 'உள்நுழைவு & ஷிப்ட் கொள்கைகள்';

  @override
  String get roleAdd => 'பங்கைச் சேர்';

  @override
  String get roleEdit => 'பங்கைத் திருத்து';

  @override
  String get roleName => 'பங்கின் பெயர்';

  @override
  String get roleDescription => 'விளக்கம்';

  @override
  String get roleDeleteConfirm =>
      'இந்தப் பங்கை நீக்கவா? இதைப் பயன்படுத்தும் பணியாளர்கள் அணுகலை இழக்கலாம்.';

  @override
  String get roleNone => 'இன்னும் பங்குகள் இல்லை';

  @override
  String get roleBuiltIn => 'உள்ளமைந்த';

  @override
  String get ssPickRole => 'ஒரு பங்கைத் தேர்ந்தெடு';

  @override
  String get ssSelectAll => 'அனைத்தையும் தேர்ந்தெடு';

  @override
  String get ssDeselectAll => 'அனைத்தையும் நீக்கு';

  @override
  String get ssSavePermissions => 'அனுமதிகளைச் சேமி';

  @override
  String get pgAppointments => 'முன்பதிவுகள்';

  @override
  String get pgPos => 'POS & செக்அவுட்';

  @override
  String get pgInventory => 'இருப்பு & சேவைகள்';

  @override
  String get pgCustomers => 'வாடிக்கையாளர் & நிதி';

  @override
  String get permViewAppointments => 'முன்பதிவுகளைப் பார்';

  @override
  String get permCreateAppointments => 'முன்பதிவுகளை உருவாக்கு';

  @override
  String get permEditCancelAppointments => 'முன்பதிவுகளைத் திருத்து / ரத்து';

  @override
  String get permCheckoutAppointments => 'முன்பதிவுகளுக்கு செக்அவுட்';

  @override
  String get permAccessPosCheckout => 'POS செக்அவுட் அணுகல்';

  @override
  String get permApplyDiscounts => 'தள்ளுபடி பயன்படுத்து';

  @override
  String get permProcessRefunds => 'பணத்தைத் திரும்பத் தருதல்';

  @override
  String get permReprintReceipts => 'ரசீதுகளை மீண்டும் அச்சிடு';

  @override
  String get permViewProducts => 'பொருட்களைப் பார்';

  @override
  String get permManageInventory => 'இருப்பை நிர்வகி';

  @override
  String get permManageServices => 'சேவைகளை நிர்வகி';

  @override
  String get permViewCustomers => 'வாடிக்கையாளர்களைப் பார்';

  @override
  String get permManageCustomers => 'வாடிக்கையாளர்களை நிர்வகி';

  @override
  String get permViewFinancialLedger => 'நிதி பேரேட்டைப் பார்';

  @override
  String get permManageStaff => 'பணியாளர் & அமைப்புகள்';

  @override
  String get ssPoliciesLocalNote =>
      'இந்தக் கொள்கைகள் இந்த தொலைபேசியில் மட்டும் சேமிக்கப்படும். இன்னும் செயல்படுத்தப்படவில்லை.';

  @override
  String get ssPoliciesHint =>
      'வலையைப் போலவே: இவை உங்கள் குழுவுக்கான நினைவூட்டல்கள்.';

  @override
  String get polRequirePin => 'செக்அவுட்டுக்கு பணியாளர் PIN தேவை';

  @override
  String get polAutoLogout => 'செயலற்ற பின் தானாக வெளியேறு (நிமிடங்கள்)';

  @override
  String get polWorkingHours => 'வேலை நேரத்தில் மட்டும் உள்நுழைவு';

  @override
  String get polOwnBookings =>
      'பணியாளர் தங்கள் முன்பதிவுகளை மட்டும் பார்க்கலாம்';

  @override
  String get polAutoAssign => 'Walk-in தானாக ஒதுக்கு';

  @override
  String get polEnforceBreaks => 'இடைவேளை அட்டவணையை அமல்படுத்து';

  @override
  String get polBreakMinutes => 'கட்டாய இடைவேளை (நிமிடங்கள்)';

  @override
  String get polSave => 'பணியாளர் கொள்கைகளைச் சேமி';

  @override
  String get secIdleTitle => 'செயலற்ற பின் தானாகப் பூட்டு';

  @override
  String secMinutes(int m) {
    return '$m நிமிடங்கள்';
  }

  @override
  String get secIdleHint =>
      'கைரேகை உள்நுழைவு இயக்கத்தில் இருந்தால் பூட்டப்படும்; இல்லையெனில் வெளியேறுவீர்கள்.';

  @override
  String get logoUpload => 'லோகோவைப் பதிவேற்று';

  @override
  String get logoRemove => 'லோகோவை நீக்கு';

  @override
  String get logoRemoveConfirm => 'சலூன் லோகோவை நீக்கவா?';

  @override
  String get logoInvalid =>
      '5 MB வரை PNG, JPG, WEBP அல்லது GIF படத்தைப் பயன்படுத்தவும்.';

  @override
  String get notifClearAll => 'அனைத்தையும் அழி';

  @override
  String get notifClearConfirm => 'அனைத்து அறிவிப்புகளையும் நீக்கவா?';

  @override
  String get notifView => 'பார்';

  @override
  String get platformMaintenance => 'திட்டமிடப்பட்ட பராமரிப்பு நடைபெறுகிறது.';

  @override
  String get shareCatalog => 'பகிர்';

  @override
  String get shareCopied => 'இணைப்பு நகலெடுக்கப்பட்டது';

  @override
  String get shareNoSlug => 'முதலில் அமைப்புகளில் Shared Web ஐ அமைக்கவும்.';

  @override
  String get commonView => 'பார்';

  @override
  String get coWalkInTitle => 'நேரடி வாடிக்கையாளர்';

  @override
  String get coWalkInBody => 'முன்பதிவு இல்லாத புதிய விற்பனை.';

  @override
  String get coLoadAppointment => 'முன்பதிவை ஏற்றவும்';

  @override
  String get coApptLoaded => 'முன்பதிவு ஏற்றப்பட்டது';

  @override
  String get coSearchProducts => 'பொருட்கள் அல்லது SKU தேடவும்';

  @override
  String get coSearchServices => 'சேவைகளைத் தேடவும்';

  @override
  String coSku(Object sku) {
    return 'SKU: $sku';
  }

  @override
  String get coAddToCart => '+ சேர்';

  @override
  String get coShowMore => 'மேலும் காட்டு';

  @override
  String get coCart => 'கூடை';

  @override
  String get coCartEmpty =>
      'கூடை காலியாக உள்ளது. மேலே பொருட்கள் அல்லது சேவைகளைச் சேர்க்கவும்.';

  @override
  String get coCustomerDetails => 'வாடிக்கையாளர் விவரங்கள்';

  @override
  String get coClientName => 'வாடிக்கையாளர் பெயர் (விருப்பம்)';

  @override
  String get coWhatsAppPhone => 'தொலைபேசி (WhatsApp ரசீதுக்கு)';

  @override
  String get coBillingBreakdown => 'பில் விவரம்';

  @override
  String get coPayments => 'கட்டணங்கள்';

  @override
  String get coPaymentMethod => 'கட்டண முறை';

  @override
  String get coTotalPaid => 'செலுத்திய மொத்தம்';

  @override
  String get coResetPos => 'POS மீட்டமை';

  @override
  String get coResetConfirm => 'கூடையை அழித்து புதிய விற்பனையைத் தொடங்கவா?';

  @override
  String get coNoProductsInCategory => 'இந்த வகையில் பொருட்கள் இல்லை.';

  @override
  String coNoServicesMatch(Object q) {
    return '\"$q\" உடன் பொருந்தும் சேவைகள் இல்லை.';
  }

  @override
  String coNoProductsMatch(Object q) {
    return '\"$q\" உடன் பொருந்தும் பொருட்கள் இல்லை.';
  }

  @override
  String coAdded(Object name) {
    return 'சேர்க்கப்பட்டது: $name';
  }

  @override
  String get coMethodCash => 'பணம்';

  @override
  String get coMethodCard => 'கிரெடிட்/டெபிட் அட்டை';

  @override
  String get coMethodBank => 'வங்கி பரிமாற்றம்';

  @override
  String get coMethodDigital => 'டிஜிட்டல்/QR';

  @override
  String get gsTabProfile => 'சலூன் சுயவிவரம்';

  @override
  String get gsTabFinancial => 'நிதி & பிராந்தியம்';

  @override
  String get gsTabOperations => 'தினசரி செயல்பாடுகள்';

  @override
  String get gsPhone => 'அதிகாரப்பூர்வ தொலைபேசி எண்';

  @override
  String get gsEmail => 'தொடர்பு மின்னஞ்சல்';

  @override
  String get settingsSaved => 'அமைப்புகள் சேமிக்கப்பட்டன!';

  @override
  String get gsLogo => 'சலூன் லோகோ';

  @override
  String get logoHint => 'PNG, JPG, WEBP அல்லது GIF, அதிகபட்சம் 5 MB.';

  @override
  String get logoUploaded => 'லோகோ பதிவேற்றப்பட்டது';

  @override
  String get logoRemoved => 'லோகோ நீக்கப்பட்டது';

  @override
  String get gsLanguageNote => 'இந்த தொலைபேசியில் app மொழியையும் மாற்றும்.';

  @override
  String get settingsAppearance => 'தோற்றம்';

  @override
  String get themeLight => 'வெளிர்';

  @override
  String get themeDark => 'இருண்ட';

  @override
  String get themeSystem => 'கணினி';

  @override
  String get settingsAppOnly => 'இந்த தொலைபேசி';

  @override
  String get commonFixErrors => 'குறிக்கப்பட்ட புலங்களைச் சரிசெய்யவும்.';

  @override
  String get catTabProduct => 'பொருள்';

  @override
  String get catTabService => 'சேவை';

  @override
  String get catTabExpense => 'செலவு';

  @override
  String categoryItems(Object n) {
    return '$n உருப்படிகள்';
  }

  @override
  String get refShareTitle => 'உங்கள் குறியீட்டைப் பகிரவும்';

  @override
  String get refCopy => 'குறியீட்டை நகலெடு';

  @override
  String get refCopied => 'குறியீடு நகலெடுக்கப்பட்டது';

  @override
  String get refWhatsApp => 'WhatsApp மூலம் அழைக்கவும்';

  @override
  String refInviteText(Object code, Object link) {
    return 'நான் பயன்படுத்தும் சலூன் POS ஆன Salora வில் சேருங்கள். எனது பரிந்துரைக் குறியீடு $code உடன் பதிவு செய்தால் இருவருக்கும் வெகுமதி. $link';
  }

  @override
  String get refTotal => 'மொத்த பரிந்துரைகள்';

  @override
  String get refSuccessful => 'வெற்றிகரமான செயல்படுத்தல்கள்';

  @override
  String get refRewards => 'பெற்ற வெகுமதிகள்';

  @override
  String get refHowTitle => 'பரிந்துரைத் திட்டம் எப்படி செயல்படுகிறது';

  @override
  String get refStep1 => 'உங்கள் குறியீட்டைப் பகிரவும்';

  @override
  String get refStep1Body =>
      'உங்கள் பரிந்துரைக் குறியீட்டை மற்ற சலூன் உரிமையாளர்களுக்கு அனுப்பவும்.';

  @override
  String get refStep2 => 'அவர்கள் பதிவு செய்கிறார்கள்';

  @override
  String get refStep2Body =>
      'அவர்கள் உங்கள் குறியீட்டுடன் Salora வில் பதிவு செய்கிறார்கள்.';

  @override
  String get refStep3 => 'இருவருக்கும் வெகுமதி';

  @override
  String get refStep3Body =>
      'அவர்களின் கணக்கு செயல்பட்டதும் இருவருக்கும் இலவச சந்தா நேரம் கிடைக்கும்.';

  @override
  String get refHistory => 'பரிந்துரைத்த சலூன்களின் வரலாறு';

  @override
  String get refNoneYet => 'இன்னும் பரிந்துரைகள் இல்லை';

  @override
  String get sharedWebSeoTitle => 'SEO தலைப்பு';

  @override
  String get sharedWebSeoDesc => 'SEO விளக்கம்';

  @override
  String errorServer(Object code) {
    return 'சேவையகத்தில் சிக்கல் (பிழை $code). பின்னர் மீண்டும் முயற்சிக்கவும்.';
  }

  @override
  String roleStaffCount(Object n) {
    return '$n ஊழியர்கள்';
  }

  @override
  String get loginForbidden =>
      'உங்கள் கணக்கிற்கு அணுகல் அனுமதி இல்லை. சலூன் உரிமையாளரைத் தொடர்பு கொள்ளவும்.';

  @override
  String get sessionExpired =>
      'உங்கள் அமர்வு காலாவதியானது. மீண்டும் உள்நுழையவும்.';

  @override
  String get bioNotSetUp =>
      'இந்த தொலைபேசியில் கைரேகை அல்லது முகம் அமைக்கப்படவில்லை. biometric login பயன்படுத்த தொலைபேசி Settings இல் ஒன்றைச் சேர்க்கவும்.';

  @override
  String get navDashboardShort => 'முகப்பு';

  @override
  String get navAppointmentsShort => 'முன்பதிவு';

  @override
  String get navPosShort => 'POS';

  @override
  String get navProductsShort => 'பொருட்கள்';

  @override
  String get resetTitle => 'கடவுச்சொல்லை மீட்டமை';

  @override
  String resetStep(Object n) {
    return 'படி $n / 3';
  }

  @override
  String get resetEmailHint =>
      'உங்கள் கணக்கு மின்னஞ்சலை உள்ளிடவும். 6 இலக்க குறியீடு அனுப்பப்படும்.';

  @override
  String resetCodeHint(Object email) {
    return '$email க்கு அனுப்பிய 6 இலக்க குறியீட்டை உள்ளிடவும்.';
  }

  @override
  String get resetCode => '6 இலக்க குறியீடு';

  @override
  String get resetCodeInvalid => '6 இலக்கங்களை உள்ளிடவும்.';

  @override
  String get resetResend => 'குறியீட்டை மீண்டும் அனுப்பு';

  @override
  String resetResendIn(Object s) {
    return '$s வினாடிகளில் மீண்டும் அனுப்பு';
  }

  @override
  String get resetResent => 'புதிய குறியீடு அனுப்பப்பட்டது.';

  @override
  String get resetNewPassword => 'புதிய கடவுச்சொல்';

  @override
  String get resetConfirmPassword => 'புதிய கடவுச்சொல்லை உறுதிப்படுத்து';

  @override
  String get resetPasswordMismatch => 'கடவுச்சொற்கள் பொருந்தவில்லை.';

  @override
  String get resetContinue => 'தொடர்';

  @override
  String get resetSave => 'புதிய கடவுச்சொல்லைச் சேமி';

  @override
  String get resetDone =>
      'கடவுச்சொல் மாற்றப்பட்டது. புதிய கடவுச்சொல்லுடன் உள்நுழையவும்.';

  @override
  String get errorTimeout =>
      'சர்வர் பதிலளிக்க தாமதமாகிறது. சிறிது நேரத்தில் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get passwordShow => 'கடவுச்சொல்லைக் காட்டு';

  @override
  String get passwordHide => 'கடவுச்சொல்லை மறை';

  @override
  String get passwordTooShort =>
      'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்.';

  @override
  String get registerTitle => 'சலூன் கணக்கை உருவாக்கு';

  @override
  String get registerStepOwner => 'உரிமையாளர் விவரங்கள்';

  @override
  String get registerStepOtp => 'OTP சரிபார்ப்பு';

  @override
  String get registerStepSalon => 'சலூன் விவரங்கள்';

  @override
  String get registerStepDone => 'முடிந்தது';

  @override
  String registerStepOf(Object n, Object name) {
    return 'படி $n / 4: $name';
  }

  @override
  String get registerOwnerTitle => 'உரிமையாளர் விவரங்கள்';

  @override
  String get registerOwnerSubtitle =>
      'உங்கள் சலூனைப் பதிவு செய்ய உரிமையாளர் விவரங்களை உள்ளிடவும்';

  @override
  String get registerFullName => 'முழுப் பெயர்';

  @override
  String get registerFullNameHint => 'எ.கா. கசுன் பெரேரா';

  @override
  String get registerFullNameError => 'உங்கள் முழுப் பெயரை உள்ளிடவும்.';

  @override
  String get registerEmail => 'மின்னஞ்சல் முகவரி';

  @override
  String get registerMobile => 'கைபேசி எண்';

  @override
  String get registerConfirmPassword => 'கடவுச்சொல்லை உறுதிப்படுத்து';

  @override
  String get registerReferral => 'பரிந்துரைக் குறியீடு';

  @override
  String get registerReferralHint => 'எ.கா. GLAM-7X9K2';

  @override
  String get registerReferralChecking => 'குறியீட்டைச் சரிபார்க்கிறது…';

  @override
  String registerReferredBy(Object name) {
    return '$name பரிந்துரைத்தது';
  }

  @override
  String get registerPartnerSalon => 'கூட்டாளர் சலூன்';

  @override
  String get registerReferralBonus => 'போனஸ் சேர்க்கப்பட்டது';

  @override
  String get registerReferralNotFound =>
      'பரிந்துரைக் குறியீடு கிடைக்கவில்லை. அது இல்லாமலும் தொடரலாம்.';

  @override
  String get registerTerms =>
      'சேவை விதிமுறைகள் மற்றும் தனியுரிமைக் கொள்கையை ஏற்கிறேன்.';

  @override
  String get registerTermsError => 'சேவை விதிமுறைகளை ஏற்கவும்.';

  @override
  String get registerContinueVerify => 'சரிபார்ப்புக்குத் தொடர்';

  @override
  String get registerSendingCode => 'குறியீட்டை அனுப்புகிறது...';

  @override
  String get registerHaveAccount => 'ஏற்கனவே கணக்கு உள்ளதா?';

  @override
  String get registerSignIn => 'உள்நுழை';

  @override
  String get registerOtpTitle => 'OTP சரிபார்ப்பு';

  @override
  String get registerOtpSubtitle =>
      'உங்களைச் சரிபார்க்க அனுப்பிய 6 இலக்கக் குறியீட்டை உள்ளிடவும்';

  @override
  String get registerYourEmail => 'உங்கள் மின்னஞ்சல்';

  @override
  String get registerYourPhone => 'உங்கள் தொலைபேசி';

  @override
  String get registerOtpLabel => 'சரிபார்ப்புக் குறியீடு';

  @override
  String get registerVerify => 'சரிபார்த்துத் தொடர்';

  @override
  String get registerVerifying => 'சரிபார்க்கிறது...';

  @override
  String get registerEditDetails => 'விவரங்களைத் திருத்து';

  @override
  String get registerResend => 'குறியீட்டை மீண்டும் அனுப்பு';

  @override
  String get registerSalonTitle => 'சலூன் விவரங்கள்';

  @override
  String get registerSalonSubtitle =>
      'உங்கள் சலூனின் இடம் மற்றும் அடிப்படை விவரங்களை அமைக்கவும்';

  @override
  String get registerSalonName => 'சலூன் பெயர்';

  @override
  String get registerSalonNameHint => 'எ.கா. Glamour Hair & Beauty Lounge';

  @override
  String get registerSalonNameError => 'சலூன் பெயரை உள்ளிடவும்.';

  @override
  String get registerSlug => 'பொது இணைப்புப் பெயர்';

  @override
  String get registerSlugChecking => 'இணைப்புப் பெயரைச் சரிபார்க்கிறது…';

  @override
  String get registerSlugFree => 'இந்த இணைப்புப் பெயர் கிடைக்கிறது.';

  @override
  String get registerSlugTaken =>
      'இந்த இணைப்புப் பெயர் ஏற்கனவே பயன்பாட்டில் உள்ளது. வேறொன்றை முயலவும்.';

  @override
  String get registerAddress => 'தெரு முகவரி';

  @override
  String get registerAddressHint => 'எ.கா. 45 காலி வீதி, பம்பலப்பிட்டி';

  @override
  String get registerAddressError => 'சலூனின் தெரு முகவரியை உள்ளிடவும்.';

  @override
  String get registerCity => 'நகரம்';

  @override
  String get registerCityError => 'நகரத்தை உள்ளிடவும்.';

  @override
  String get registerDistrict => 'மாவட்டம்';

  @override
  String get registerSalonPhone => 'சலூன் தொலைபேசி';

  @override
  String get registerSalonEmail => 'சலூன் மின்னஞ்சல்';

  @override
  String get registerComplete => 'பதிவை முடி';

  @override
  String get registerCreating => 'சலூன் கணக்கை உருவாக்குகிறது...';

  @override
  String get registerBack => 'பின் செல்';

  @override
  String get registerDoneTitle => 'பதிவு வெற்றிகரமாக முடிந்தது';

  @override
  String registerDoneSubtitle(Object salon) {
    return '$salon முன்பதிவுகளுக்கும் விற்பனைக்கும் தயார்.';
  }

  @override
  String get registerAdmin => 'நிர்வாகி';

  @override
  String get registerShareEarn => 'பகிர்ந்து இலவச மாதங்களைப் பெறுங்கள்';

  @override
  String get registerYourReferral => 'உங்கள் பரிந்துரைக் குறியீடு';

  @override
  String get registerLaunch => 'POS Dashboard-ஐத் திற';

  @override
  String get registerDiscardTitle => 'பதிவைக் கைவிடவா?';

  @override
  String get registerDiscardMessage =>
      'நீங்கள் உள்ளிட்ட விவரங்கள் இழக்கப்படும்.';

  @override
  String get registerDiscard => 'கைவிடு';

  @override
  String get phoneHint => 'எ.கா. 0711415147 அல்லது 711415147';

  @override
  String get phoneRequired => 'தொலைபேசி எண் தேவை.';

  @override
  String get phoneInvalid =>
      'சரியான இலங்கை எண்ணை உள்ளிடவும் (எ.கா. 0711415147 அல்லது 711415147).';

  @override
  String get navWebOrders => 'இணைய ஆர்டர்கள்';

  @override
  String get orderAll => 'அனைத்து ஆர்டர்கள்';

  @override
  String get orderPending => 'நிலுவையில்';

  @override
  String get orderReady => 'எடுக்கத் தயார்';

  @override
  String get orderCompleted => 'முடிந்தது';

  @override
  String get orderCancelled => 'ரத்து செய்யப்பட்டது';

  @override
  String get orderStatTotal => 'மொத்த ஆர்டர்கள்';

  @override
  String get orderSearch => 'இணைய ஆர்டர்களைத் தேடு...';

  @override
  String get orderNone => 'இணைய ஆர்டர்கள் இல்லை';

  @override
  String get orderNoneMessage =>
      'உங்கள் Share Web கடையில் வாடிக்கையாளர்கள் செய்யும் ஆர்டர்கள் இங்கே தோன்றும்.';

  @override
  String orderItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பொருட்கள்',
      one: '1 பொருள்',
    );
    return '$_temp0';
  }

  @override
  String get orderMarkReady => 'தயார் எனக் குறி';

  @override
  String get orderMarkReadyFull => 'எடுக்கத் தயார் எனக் குறி';

  @override
  String get orderProceedCheckout => 'செக்அவுட்-க்குத் தொடர்';

  @override
  String get orderPrintBill => 'பில் அச்சிடு';

  @override
  String get orderPrintShare => 'பில் அச்சிடு / பகிர்';

  @override
  String get orderCancel => 'ஆர்டரை ரத்து செய்';

  @override
  String orderCancelTitle(Object number) {
    return '#$number ஆர்டரை ரத்து செய்யவா?';
  }

  @override
  String get orderCancelMessage =>
      'வாடிக்கையாளரின் ஆர்டர் ரத்து எனக் குறிக்கப்படும்.';

  @override
  String orderMarkedAs(Object number, Object status) {
    return '$number ஆர்டர் $status எனக் குறிக்கப்பட்டது.';
  }

  @override
  String orderTitle(Object number) {
    return 'ஆர்டர் #$number';
  }

  @override
  String get orderCustomer => 'வாடிக்கையாளர்';

  @override
  String get orderTotalAmount => 'மொத்தத் தொகை';

  @override
  String get orderPickupTitle => 'இணைய ஆர்டர் பெறுதல்';

  @override
  String orderItemsLoaded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பொருட்கள் கூடையில் சேர்க்கப்பட்டன',
      one: '1 பொருள் கூடையில் சேர்க்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String get orderSwitchWalkIn => 'Walk-in விற்பனைக்கு மாறு';

  @override
  String orderAlreadyDone(Object number) {
    return 'இணைய ஆர்டர் #$number ஏற்கனவே செக்அவுட் செய்து முடிந்தது.';
  }

  @override
  String orderWasCancelled(Object number) {
    return 'இணைய ஆர்டர் #$number ரத்து செய்யப்பட்டதால் செக்அவுட் செய்ய முடியாது.';
  }

  @override
  String get notesTitle => 'சிகிச்சை / ஒவ்வாமைக் குறிப்புகள்';

  @override
  String get notesHint =>
      'எ.கா. முடிச் சாயத்தால் சிறிது சிவப்பு, வாசனைக்கு ஒவ்வாமை, அடுத்த முறை மென்மையான கலவை...';

  @override
  String get notesPresetAllergy => 'ஒவ்வாமை எதிர்வினை குறிக்கப்பட்டது';

  @override
  String get notesPresetSensitive => 'உணர்திறன் உச்சந்தலை / தோல்';

  @override
  String get notesPresetAmmoniaFree => 'அமோனியா இல்லாத கலவையைப் பயன்படுத்து';

  @override
  String get notesPresetPatchTest => 'அடுத்த முறை patch test தேவை';

  @override
  String apptScheduledRefuse(Object date) {
    return 'இந்த முன்பதிவு $date க்கு திட்டமிடப்பட்டுள்ளது. செக்அவுட் செய்யும் முன் இன்றைக்கு மாற்றவும்.';
  }

  @override
  String apptScheduledOn(Object date) {
    return 'திட்டமிடப்பட்டது ($date)';
  }

  @override
  String get calList => 'பட்டியல்';

  @override
  String get calCalendar => 'நாட்காட்டி';

  @override
  String get calPrevMonth => 'முந்தைய மாதம்';

  @override
  String get calNextMonth => 'அடுத்த மாதம்';

  @override
  String get calToday => 'இன்று';

  @override
  String calMonthTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இந்த மாதம் $count முன்பதிவுகள்',
      one: 'இந்த மாதம் 1 முன்பதிவு',
      zero: 'இந்த மாதம் முன்பதிவுகள் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String calCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முன்பதிவுகள்',
      one: '1 முன்பதிவு',
      zero: 'முன்பதிவுகள் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get calNoAppointments => 'இந்த நாளில் முன்பதிவுகள் இல்லை.';

  @override
  String get searchBy => 'தேடல் வகை';

  @override
  String get searchFieldAll => 'அனைத்து புலங்கள்';

  @override
  String get searchFieldOrderId => 'ஆர்டர் எண்';

  @override
  String get searchFieldClient => 'வாடிக்கையாளர் பெயர்';

  @override
  String get searchFieldService => 'சேவை';

  @override
  String get searchFieldSpecialist => 'நிபுணர்';

  @override
  String get apptPrint => 'பில் அச்சிடு / பகிர்';

  @override
  String get customerSortRecent => 'சமீபத்திய';

  @override
  String get customerSortVisits => 'வருகைகள்';

  @override
  String get customerSortSpent => 'செலவு';

  @override
  String get customerSortName => 'பெயர்';

  @override
  String get commonSortBy => 'வரிசைப்படுத்து';

  @override
  String customerAlso(Object names) {
    return 'மேலும்: $names';
  }

  @override
  String get customerAlsoKnownAs => 'இப்படியும் சேமிக்கப்பட்டது';

  @override
  String get searchTitle => 'தேடு';

  @override
  String get searchHint => 'முன்பதிவு, வாடிக்கையாளர், ஆர்டர் தேடு…';

  @override
  String get searchClear => 'தேடலை அழி';

  @override
  String get searchQuickPages => 'விரைவுப் பக்கங்கள்';

  @override
  String get searchMinChars => 'தேட குறைந்தது 2 எழுத்துகளை உள்ளிடவும்.';

  @override
  String searchNoResults(Object query) {
    return '\"$query\" க்கு முடிவுகள் இல்லை.';
  }

  @override
  String get dashLowStockTitle => 'குறைந்த இருப்பு எச்சரிக்கை';

  @override
  String dashLowStockBody(Object low, Object out) {
    return 'குறைவு $low · இருப்பு இல்லை $out. நிரப்பத் தட்டவும்.';
  }

  @override
  String apptConflict(String staff, String time, String number) {
    return '$staff க்கு $time மணிக்கு ஏற்கனவே முன்பதிவு உள்ளது ($number). வேறு நேரம் அல்லது ஊழியரைத் தேர்ந்தெடுக்கவும்.';
  }

  @override
  String loginLockedMinutes(String time) {
    return 'அதிகமான முயற்சிகள். $time நிமிடங்களில் மீண்டும் முயற்சிக்கவும்.';
  }

  @override
  String loginLockedSeconds(String seconds) {
    return 'அதிகமான முயற்சிகள். $seconds வினாடிகளில் மீண்டும் முயற்சிக்கவும்.';
  }

  @override
  String get accountDeleteButton => 'எனது கணக்கை நீக்கு';

  @override
  String get accountDeleteTitle => 'உங்கள் கணக்கை நீக்கவா?';

  @override
  String get accountDeleteMessage =>
      'இது உங்கள் Salora POS கணக்கை நிரந்தரமாக நீக்கும். நீங்கள் வெளியேற்றப்படுவீர்கள், இந்தக் கணக்கில் மீண்டும் உள்நுழைய முடியாது. உறுதிப்படுத்த கடவுச்சொல்லை உள்ளிடவும்.';

  @override
  String get accountDeleteConfirm => 'கணக்கை நீக்கு';

  @override
  String get accountDeletePasswordRequired => 'கடவுச்சொல்லை உள்ளிடவும்';

  @override
  String get accountDeleteUnavailable =>
      'கணக்கு நீக்கம் இன்னும் சர்வரில் இல்லை. பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get accountDeleteFailed =>
      'கணக்கை நீக்க முடியவில்லை. கடவுச்சொல் மற்றும் இணையத்தைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get accountDeleteDone => 'உங்கள் கணக்கு நீக்கப்பட்டது';

  @override
  String get rootWarningTitle => 'ரூட் செய்யப்பட்ட தொலைபேசி';

  @override
  String get rootWarningMessage =>
      'இந்தத் தொலைபேசி ரூட் செய்யப்பட்டுள்ளது. உங்கள் சலூன் தரவு குறைவான பாதுகாப்புடன் இருக்கலாம். ஆப் தொடர்ந்து வேலை செய்யும்.';

  @override
  String get rootWarningOk => 'புரிந்தது';

  @override
  String get busyPleaseWait =>
      'கட்டணம் நடைபெறுகிறது. தயவுசெய்து காத்திருக்கவும்.';

  @override
  String get coQtyLess => 'ஒன்று குறை';

  @override
  String get coQtyMore => 'ஒன்று கூட்டு';

  @override
  String get coQtyRemove => 'வண்டியிலிருந்து நீக்கு';

  @override
  String get coOfflineSaleNote =>
      'இணையம் இல்லை. இந்த பில் தொலைபேசியில் சேமிக்கப்பட்டு, இணையம் வந்ததும் தானாக அனுப்பப்படும்.';

  @override
  String coOfflineReceiptNote(String number) {
    return 'ஆஃப்லைன் பில் $number. இணையம் வந்ததும் அது தானாக சர்வருக்கு அனுப்பப்படும்.';
  }

  @override
  String get syncTitle => 'ஆஃப்லைன் பில்கள்';

  @override
  String syncButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஆஃப்லைன் பில்கள்',
      one: '1 ஆஃப்லைன் பில்',
    );
    return '$_temp0';
  }

  @override
  String syncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்கள் அனுப்பக் காத்திருக்கின்றன.',
      one: '1 பில் அனுப்பக் காத்திருக்கிறது.',
      zero: 'அனுப்ப எதுவும் இல்லை.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'இப்போது அனுப்பு';

  @override
  String get syncRunning => 'அனுப்புகிறது…';

  @override
  String get syncNeedsInternet => 'அவற்றை அனுப்ப இணையத்துடன் இணைக்கவும்.';

  @override
  String get syncProblems => 'சிக்கல்கள்';

  @override
  String get syncNoProblems =>
      'சிக்கல்கள் இல்லை. ஒவ்வொரு பில்லும் சர்வரை அடைந்தது அல்லது அனுப்பக் காத்திருக்கிறது.';

  @override
  String get syncStatusFailed => 'ஏற்கப்படவில்லை';

  @override
  String get syncStatusCheck => 'சரிபார்க்க வேண்டும்';

  @override
  String get syncStatusWarning => 'குறிப்புடன் அனுப்பப்பட்டது';

  @override
  String get syncCheckHelp =>
      'சர்வர் நேரத்தில் பதிலளிக்கவில்லை. இணைய ஆப்பில் இந்த பில்லைத் தேடுங்கள். அது இருந்தால் \"சர்வரில் உள்ளது\" என்பதைத் தட்டவும். இல்லையெனில் \"மீண்டும் அனுப்பு\" என்பதைத் தட்டவும்.';

  @override
  String get syncWarnStock =>
      'இந்த பில்லில் ஒரு பொருளின் இருப்பு பூஜ்ஜியத்திற்குக் கீழே சென்றது. இருப்பை எண்ணவும்.';

  @override
  String get syncWarnPrice =>
      'சர்வர் மொத்தம் வாடிக்கையாளர் செலுத்தியதிலிருந்து வேறுபடுகிறது (ஆஃப்லைனில் இருந்தபோது விலை மாறியது).';

  @override
  String get syncSendAgain => 'மீண்டும் அனுப்பு';

  @override
  String get syncOnServer => 'சர்வரில் உள்ளது';

  @override
  String get syncViewBill => 'பில்லைப் பார்';

  @override
  String get syncOk => 'சரி';

  @override
  String get syncDelete => 'நீக்கு';

  @override
  String get syncDeleteTitle => 'இந்த ஆஃப்லைன் பில்லை நீக்கவா?';

  @override
  String syncDeleteMessage(String number) {
    return 'சர்வர் $number பில்லை ஒருபோதும் ஏற்கவில்லை. இது இந்தத் தொலைபேசியிலிருந்து நிரந்தரமாக நீக்கப்படும்.';
  }

  @override
  String syncServerNumber(String number) {
    return 'சர்வர் எண்: $number';
  }

  @override
  String get logoutUnsyncedTitle => 'பில்கள் இன்னும் அனுப்பப்படவில்லை';

  @override
  String logoutUnsyncedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஆஃப்லைன் பில்கள் இன்னும் சர்வரில் இல்லை.',
      one: '1 ஆஃப்லைன் பில் இன்னும் சர்வரில் இல்லை.',
    );
    return '$_temp0 அவை இந்தத் தொலைபேசியில் இருக்கும், நீங்கள் மீண்டும் உள்நுழையும்போது அனுப்பப்படும்.';
  }

  @override
  String get logoutUnsyncedStaff =>
      'முதலில் அனுப்பவும், அல்லது உரிமையாளரிடம் கேட்கவும்.';

  @override
  String get logoutAnyway => 'எப்படியும் வெளியேறு';

  @override
  String get offlineCannotDo => 'இணையம் இல்லாததால் இதை இப்போது செய்ய முடியாது.';

  @override
  String get customerSavedOffline =>
      'தொலைபேசியில் சேமிக்கப்பட்டது. இணையம் வந்ததும் வாடிக்கையாளர் சர்வருக்கு அனுப்பப்படுவார்.';

  @override
  String get refundButton => 'பணத்தைத் திருப்பு';

  @override
  String refundTitle(String number) {
    return '$number திருப்பிச் செலுத்தல்';
  }

  @override
  String get refundItems => 'எவை திரும்பப் போகின்றன?';

  @override
  String get refundReason => 'காரணம்';

  @override
  String get refundReasonWrong => 'தவறான பொருள்';

  @override
  String get refundReasonUnhappy => 'வாடிக்கையாளர் திருப்தியில்லை';

  @override
  String get refundReasonNotDone => 'சேவை செய்யப்படவில்லை';

  @override
  String get refundReasonOther => 'மற்றவை';

  @override
  String get refundReasonHint => 'காரணத்தை எழுதவும்';

  @override
  String get refundMethod => 'திருப்பிச் செலுத்தும் முறை';

  @override
  String get refundAmount => 'திருப்பித் தொகை';

  @override
  String refundLeft(String amount) {
    return 'இன்னும் திருப்பக்கூடியது: $amount';
  }

  @override
  String refundConfirm(String amount) {
    return '$amount திருப்பவா? இதை மாற்ற முடியாது.';
  }

  @override
  String get refundDone => 'திருப்பிச் செலுத்தல் சேமிக்கப்பட்டது';

  @override
  String get refundTooOld =>
      'பில்லிலிருந்து 7 நாட்களுக்குள் மட்டுமே திருப்பிச் செலுத்த முடியும்.';

  @override
  String get refundTooMuch => 'இது இன்னும் திருப்பக்கூடியதை விட அதிகம்.';

  @override
  String get refundNothing =>
      'திருப்ப குறைந்தது ஒரு பொருளைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get refundReasonMissing => 'காரணத்தை எழுதவும்.';

  @override
  String get refundReceiptTitle => 'திருப்பிச் செலுத்தல்';

  @override
  String refundOriginal(String number) {
    return 'அசல் பில் $number';
  }

  @override
  String refundBy(String name) {
    return '$name மூலம்';
  }

  @override
  String get refundHistory => 'திருப்பிச் செலுத்தல்கள்';

  @override
  String get syncOnServerTitle => 'இந்த பில் உண்மையில் சர்வரில் உள்ளதா?';

  @override
  String syncOnServerMessage(String number, String amount, String time) {
    return 'இணைய ஆப்பில் $number பில்லை ($amount, $time) கண்டுபிடித்தால் மட்டுமே ஆம் என்பதைத் தட்டவும். இது மீண்டும் அனுப்பப்படாது.';
  }

  @override
  String get syncYesOnServer => 'ஆம், அது உள்ளது';

  @override
  String get printerTitle => 'பிரிண்டர்';

  @override
  String get printerSub => 'Bluetooth ரசீது பிரிண்டர் (58 / 80 mm)';

  @override
  String get printerNone => 'பிரிண்டர் தேர்வு செய்யப்படவில்லை';

  @override
  String get printerChoose => 'இணைக்கப்பட்ட பிரிண்டர்கள்';

  @override
  String get printerPairHelp =>
      'முதலில் போனின் Bluetooth அமைப்புகளில் பிரிண்டரை இணைத்து, பின் Refresh தட்டவும்.';

  @override
  String get printerNoPaired => 'இணைக்கப்பட்ட Bluetooth சாதனங்கள் இல்லை.';

  @override
  String get printerRefresh => 'Refresh';

  @override
  String get printerPaper => 'காகித அகலம்';

  @override
  String get printer58 => '58 mm (சிறியது)';

  @override
  String get printer80 => '80 mm (அகலம்)';

  @override
  String get printerAutoPrint => 'ஒவ்வொரு விற்பனைக்குப் பின்னும் அச்சிடு';

  @override
  String get printerCopies => 'நகல்கள்';

  @override
  String get printerAlwaysImage => 'எப்போதும் படமாக அச்சிடு';

  @override
  String get printerAlwaysImageSub =>
      'ஆங்கில எழுத்துகள் தவறாக அச்சானால் இதை இயக்கவும். சிங்களம் மற்றும் தமிழ் எப்போதும் படமாக அச்சாகும்.';

  @override
  String get printerTest => 'சோதனை அச்சு';

  @override
  String get printerPreview => 'முன்னோட்டம்';

  @override
  String get printerTestText =>
      'சோதனை அச்சு. இதைப் படிக்க முடிந்தால் பிரிண்டர் வேலை செய்கிறது.';

  @override
  String get printerPreviewTitle => 'அச்சு முன்னோட்டம்';

  @override
  String get printPrint => 'அச்சிடு';

  @override
  String get printDone => 'பிரிண்டருக்கு அனுப்பப்பட்டது';

  @override
  String get printErrNoPrinter =>
      'பிரிண்டர் தேர்வு செய்யப்படவில்லை. Settings > Printer இல் தேர்வு செய்யவும்.';

  @override
  String get printErrPermission =>
      'அச்சிட Salora POS க்கு \"Nearby devices\" அனுமதி கொடுக்கவும்.';

  @override
  String get printErrBluetoothOff => 'அச்சிட Bluetooth ஐ இயக்கவும்.';

  @override
  String get printErrConnect =>
      'பிரிண்டரை அடைய முடியவில்லை. அது இயக்கத்திலும் அருகிலும் உள்ளதா?';

  @override
  String get printErrWrite => 'அச்சிடுதல் நின்றது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get printRetry => 'மீண்டும் முயற்சி';

  @override
  String get pushAskTitle => 'அறிவிப்புகள் வேண்டுமா?';

  @override
  String get pushAskMessage =>
      'புதிய சந்திப்புகள், புதிய இணைய ஆர்டர்கள் மற்றும் குறைந்த இருப்பு பற்றி ஆப் மூடியிருந்தாலும் Salora POS உங்களுக்குத் தெரிவிக்கும். போன் அமைப்புகளில் எப்போது வேண்டுமானாலும் இதை நிறுத்தலாம்.';

  @override
  String get pushAskAllow => 'அறிவிப்புகளை அனுமதி';

  @override
  String get pushAskLater => 'இப்போது வேண்டாம்';

  @override
  String get pushChannelAppointments => 'சந்திப்புகள்';

  @override
  String get pushChannelOrders => 'இணைய ஆர்டர்கள்';

  @override
  String get pushChannelStock => 'குறைந்த இருப்பு';

  @override
  String get devTestCrash => 'DEV: test crash report';

  @override
  String get devFirebaseOff =>
      'இந்த build இல் Firebase அமைக்கப்படவில்லை (google-services.json இல்லை).';
}
