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
  String get fieldEmailInvalid => 'වලංගු ඊමේල් ලිපිනයක් ඇතුළත් කරන්න';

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
  String get languagePickerSubtitle => 'මෙය පසුව Settings වලින් වෙනස් කළ හැක.';

  @override
  String get dashToday => 'අද';

  @override
  String get dashThisWeek => 'මේ සතිය';

  @override
  String get dashThisMonth => 'මේ මාසය';

  @override
  String get dashRevenue => 'ආදායම';

  @override
  String get dashAppointments => 'හමුවීම්';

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
  String get dashChangeNew => 'නව';

  @override
  String get dashVsYesterday => 'ඊයේට සාපේක්ෂව';

  @override
  String get dashVsLastWeek => 'පසුගිය සතියට සාපේක්ෂව';

  @override
  String get dashVsLastMonth => 'පසුගිය මාසයට සාපේක්ෂව';

  @override
  String get dashVsLastYear => 'පසුගිය වසරට සාපේක්ෂව';

  @override
  String get dashVsPrev7Days => 'පෙර දින 7ට සාපේක්ෂව';

  @override
  String get dashVsPrev30Days => 'පෙර දින 30ට සාපේක්ෂව';

  @override
  String get commonAdd => 'එක් කරන්න';

  @override
  String get commonEdit => 'සංස්කරණය';

  @override
  String get commonDelete => 'මකන්න';

  @override
  String get commonSaved => 'සුරකින ලදී';

  @override
  String get commonDeleted => 'මකා දමන ලදී';

  @override
  String get commonActive => 'සක්‍රීයයි';

  @override
  String get commonInactive => 'අක්‍රීයයි';

  @override
  String get commonAll => 'සියල්ල';

  @override
  String get commonName => 'නම';

  @override
  String get commonPhone => 'දුරකථන';

  @override
  String get commonEmail => 'ඊමේල්';

  @override
  String get commonNotes => 'සටහන්';

  @override
  String get commonDate => 'දිනය';

  @override
  String get commonTime => 'වේලාව';

  @override
  String get commonAmount => 'මුදල';

  @override
  String get commonCategory => 'කාණ්ඩය';

  @override
  String get commonDescription => 'විස්තරය';

  @override
  String get commonRequired => 'මෙය අනිවාර්යයි';

  @override
  String get commonInvalidNumber => 'වලංගු අංකයක් ඇතුළත් කරන්න';

  @override
  String get commonInvalidPhone => 'වලංගු දුරකථන අංකයක් ඇතුළත් කරන්න';

  @override
  String get commonNoResults => 'ප්‍රතිඵල නැත';

  @override
  String get commonNoResultsMessage => 'වෙනත් සෙවුමක් හෝ පෙරහනක් උත්සාහ කරන්න.';

  @override
  String get commonLoadMoreFailed =>
      'තව පූරණය කළ නොහැකි විය. නැවත උත්සාහ කිරීමට ස්පර්ශ කරන්න.';

  @override
  String get errorForbidden => 'මේ සඳහා ඔබට අවසර නැත.';

  @override
  String get confirmDeleteTitle => 'මෙය මකන්නද?';

  @override
  String get confirmDeleteMessage => 'මෙය ආපසු හැරවිය නොහැක.';

  @override
  String get commonOptional => 'විකල්ප';

  @override
  String get customerAdd => 'පාරිභෝගිකයෙක් එක් කරන්න';

  @override
  String get customerEdit => 'පාරිභෝගිකයා සංස්කරණය';

  @override
  String get customerSearch => 'නම හෝ දුරකථනයෙන් සොයන්න';

  @override
  String get customerGender => 'ස්ත්‍රී/පුරුෂ භාවය';

  @override
  String get genderFemale => 'ගැහැනු';

  @override
  String get genderMale => 'පිරිමි';

  @override
  String get genderOther => 'වෙනත්';

  @override
  String get genderPreferNot => 'කීමට අකමැතියි';

  @override
  String get customerVisits => 'පැමිණීම්';

  @override
  String get customerSpent => 'මුළු වියදම';

  @override
  String get customerLastVisit => 'අවසන් පැමිණීම';

  @override
  String get customerHistory => 'පැමිණීම් ඉතිහාසය';

  @override
  String get customerNoHistory => 'තවම පැමිණීම් නැත';

  @override
  String get customerNone => 'තවම පාරිභෝගිකයන් නැත';

  @override
  String get customerNoneMessage => 'පළමු පාරිභෝගිකයා සෑදීමට එක් කරන්න ඔබන්න.';

  @override
  String get customerStatTotal => 'පාරිභෝගිකයන්';

  @override
  String get customerStatVisits => 'මුළු පැමිණීම්';

  @override
  String get customerStatRevenue => 'ආදායම';

  @override
  String get customerStatAvg => 'සාමාන්‍ය වියදම';

  @override
  String get customerDeleteMessage =>
      'මෙම පාරිභෝගික වාර්තාව මකන්නද? මෙය ආපසු හැරවිය නොහැක.';

  @override
  String get serviceAdd => 'සේවාවක් එක් කරන්න';

  @override
  String get serviceEdit => 'සේවාව සංස්කරණය';

  @override
  String get serviceSearch => 'සේවා සොයන්න';

  @override
  String get serviceDuration => 'කාලය (මිනිත්තු)';

  @override
  String get servicePrice => 'මිල';

  @override
  String get serviceNone => 'තවම සේවා නැත';

  @override
  String get serviceNoneMessage => 'ඔබේ පළමු සේවාව සෑදීමට එක් කරන්න ඔබන්න.';

  @override
  String get serviceDeleteMessage => 'මෙම සේවාව මකන්නද?';

  @override
  String serviceMinutes(String n) {
    return 'මිනි. $n';
  }

  @override
  String get serviceStatTotal => 'සේවා ගණන';

  @override
  String get serviceStatCategories => 'ප්‍රවර්ග';

  @override
  String get categoryNone => 'කාණ්ඩයක් නැත';

  @override
  String get staffAdd => 'කාර්ය මණ්ඩල සාමාජිකයෙකු එක් කරන්න';

  @override
  String get staffEdit => 'කාර්ය මණ්ඩල සාමාජිකයා සංස්කරණය';

  @override
  String get staffSearch => 'කාර්ය මණ්ඩලය සොයන්න';

  @override
  String get staffRole => 'භූමිකාව';

  @override
  String get staffCommission => 'කොමිස් (%)';

  @override
  String get staffCanPos => 'POS Terminal භාවිතා කළ හැක';

  @override
  String get staffPassword => 'මුරපදය (කාර්ය මණ්ඩල පිවිසුම)';

  @override
  String get staffPasswordShort => 'අවම වශයෙන් අකුරු 6ක්';

  @override
  String get staffNone => 'තවම කාර්ය මණ්ඩලය නැත';

  @override
  String get staffNoneMessage => 'පළමු සාමාජිකයා සෑදීමට එක් කරන්න ඔබන්න.';

  @override
  String get staffDeleteMessage =>
      'ඔවුන්ගේ POS ප්‍රවේශය සහ හමුවීම් කාලසටහන් ස්ථිරවම ඉවත් වේ.';

  @override
  String get staffStatusOnLeave => 'නිවාඩු';

  @override
  String get staffStatusBreak => 'විවේකයේ';

  @override
  String get staffBio => 'හැඳින්වීම';

  @override
  String get productAdd => 'නිෂ්පාදනයක් එක් කරන්න';

  @override
  String get productEdit => 'නිෂ්පාදනය සංස්කරණය';

  @override
  String get productSearch => 'නිෂ්පාදන සොයන්න';

  @override
  String get productSku => 'SKU';

  @override
  String get productBrand => 'වෙළඳ නාමය';

  @override
  String get productCost => 'පිරිවැය මිල';

  @override
  String get productSelling => 'විකුණුම් මිල';

  @override
  String get productStock => 'තොගය';

  @override
  String get productLowLevel => 'අඩු තොග මට්ටම';

  @override
  String get productSupplier => 'සැපයුම්කරු';

  @override
  String get productNone => 'තවම නිෂ්පාදන නැත';

  @override
  String get productNoneMessage => 'ඔබේ පළමු නිෂ්පාදනය සෑදීමට එක් කරන්න ඔබන්න.';

  @override
  String get productDeleteMessage => 'මෙම නිෂ්පාදනය මකන්නද?';

  @override
  String get productInStock => 'තොගයේ ඇත';

  @override
  String get productLowStock => 'අඩු තොගය';

  @override
  String get productOutOfStock => 'තොග අවසන්';

  @override
  String get productStockIn => 'තොග එකතු කිරීම';

  @override
  String get productAdjust => 'තොගය සකසන්න';

  @override
  String get productQuantity => 'ප්‍රමාණය';

  @override
  String get productReason => 'හේතුව';

  @override
  String get productDamaged => 'හානි වී';

  @override
  String get productLost => 'නැති වී';

  @override
  String get productCorrection => 'නිවැරදි කිරීම';

  @override
  String productStockUnits(String n) {
    return 'තොගයේ $nක්';
  }

  @override
  String get navTransactions => 'ගනුදෙනු';

  @override
  String get ledgerSearch => 'සොයන්න';

  @override
  String get ledgerDateRange => 'දින පරාසය';

  @override
  String get ledgerClearDates => 'දින ඉවත් කරන්න';

  @override
  String get incomeTotal => 'මුළු ආදායම';

  @override
  String get incomeService => 'සේවා ආදායම';

  @override
  String get incomeProduct => 'නිෂ්පාදන ආදායම';

  @override
  String get incomeNone => 'ආදායම් වාර්තා නැත';

  @override
  String get expenseTotal => 'මුළු වියදම්';

  @override
  String get expenseThisMonth => 'මෙම මාසය';

  @override
  String get expenseCategoryCount => 'කාණ්ඩ';

  @override
  String get expenseNone => 'තවම වියදම් නැත';

  @override
  String get expenseNoneMessage => 'වියදමක් සටහන් කිරීමට එක් කරන්න ඔබන්න.';

  @override
  String get expenseAdd => 'වියදමක් එක් කරන්න';

  @override
  String get expenseEdit => 'වියදම සංස්කරණය';

  @override
  String get expenseTitleField => 'මාතෘකාව';

  @override
  String get expensePayment => 'ගෙවීම් ක්‍රමය';

  @override
  String get expenseDeleteMessage => 'මෙම වියදම මකන්නද?';

  @override
  String get txCount => 'ගනුදෙනු';

  @override
  String get txReceived => 'ලැබුණු';

  @override
  String get txRefunded => 'ආපසු ගෙවූ';

  @override
  String get txNone => 'ගනුදෙනු නැත';

  @override
  String get txPayment => 'ගෙවීම';

  @override
  String get txRefund => 'ආපසු ගෙවීම';

  @override
  String get txSuccessful => 'සාර්ථකයි';

  @override
  String get txFailed => 'අසාර්ථකයි';

  @override
  String get payCash => 'මුදල්';

  @override
  String get payCard => 'කාඩ්පත';

  @override
  String get payBank => 'බැංකු මාරුව';

  @override
  String get payDigital => 'ඩිජිටල් / QR';

  @override
  String get typeService => 'සේවා';

  @override
  String get typeProduct => 'නිෂ්පාදන';

  @override
  String get apptAdd => 'නව හමුවීමක්';

  @override
  String get apptEdit => 'හමුවීම සංස්කරණය';

  @override
  String get apptSearch => 'සේවාලාභියා, දුරකථනය හෝ අංකයෙන් සොයන්න';

  @override
  String get apptNone => 'හමුවීම් නැත';

  @override
  String get apptNoneMessage =>
      'වෙනත් දිනයක් හෝ තත්ත්වයක් උත්සාහ කරන්න, නැතහොත් නව එකක් වෙන් කරන්න.';

  @override
  String get apptStatusOpen => 'බලාපොරොත්තුවෙන්';

  @override
  String get apptStatusApproved => 'තහවුරු කළ';

  @override
  String get apptStatusInProgress => 'සිදුවෙමින්';

  @override
  String get apptStatusDone => 'සම්පූර්ණයි';

  @override
  String get apptStatusCancelled => 'අවලංගුයි';

  @override
  String get apptApprove => 'අනුමත කරන්න';

  @override
  String get apptStart => 'සේවාව ආරම්භ කරන්න';

  @override
  String get apptComplete => 'සම්පූර්ණ ලෙස සලකුණු කරන්න';

  @override
  String get apptNeedsPayment => 'මුලින් Checkout හරහා ගෙවීම ලබා ගන්න.';

  @override
  String get apptCancel => 'හමුවීම අවලංගු කරන්න';

  @override
  String get apptCancelReason => 'හේතුව (විකල්ප)';

  @override
  String get apptCancelConfirm => 'මෙම හමුවීම අවලංගු කරන්නද?';

  @override
  String get apptKeep => 'තබා ගන්න';

  @override
  String get apptCheckout => 'චෙක්අවුට්';

  @override
  String get apptServices => 'සේවා';

  @override
  String get apptSelectServices => 'සේවා තෝරන්න';

  @override
  String get apptNeedService => 'අවම වශයෙන් එක් සේවාවක් තෝරන්න.';

  @override
  String get apptStaff => 'කාර්ය මණ්ඩලය';

  @override
  String get apptAnyStaff => 'ඕනෑම කෙනෙක්';

  @override
  String get apptDuration => 'කාලය';

  @override
  String get apptTotal => 'එකතුව';

  @override
  String get apptAnyDay => 'සියලු දින';

  @override
  String get apptPickDay => 'දිනයක් තෝරන්න';

  @override
  String get apptListLoadFailed =>
      'සේවා හෝ කාර්ය මණ්ඩල ලැයිස්තුව පූරණය කළ නොහැක.';

  @override
  String get coIncludeAppt => 'හමුවීමේ සේවා ඇතුළත් කරන්න';

  @override
  String get coSubtotal => 'උප එකතුව';

  @override
  String get coDiscount => 'වට්ටම (රු.)';

  @override
  String get coDiscountTooBig => 'වට්ටම උප එකතුවට වඩා වැඩි විය නොහැක.';

  @override
  String get coGrandTotal => 'මුළු එකතුව';

  @override
  String get coPaidAmount => 'ගෙවූ මුදල';

  @override
  String get coBalance => 'ගෙවීමට ඉතිරි';

  @override
  String get coChange => 'ආපසු දිය යුතු ඉතිරිය';

  @override
  String get coComplete => 'Checkout සම්පූර්ණ කරන්න';

  @override
  String get coFullRequired => 'සම්පූර්ණ කිරීමට සම්පූර්ණ ගෙවීම අවශ්‍යයි.';

  @override
  String get coOnlineOnly =>
      'මෙම විකුණුමට අන්තර්ජාලය අවශ්‍යයි (වෙබ් ඇණවුම්, බැංකු හෝ ඩිජිටල් ගෙවීම්). මුදල් සහ කාඩ් විකුණුම් offline ක්‍රියා කරයි.';

  @override
  String get coOutOfStock => 'තොග අවසන්';

  @override
  String coOnlyUnits(String n) {
    return 'ඒකක $nක් පමණක් ඇත';
  }

  @override
  String get coReceipt => 'රිසිට්පත';

  @override
  String get coInvoiceNumber => 'ඉන්වොයිසිය';

  @override
  String get coPaidStatus => 'ගෙවා ඇත';

  @override
  String get coPartialStatus => 'කොටසක් ගෙවා ඇත';

  @override
  String get coUnpaidStatus => 'ගෙවා නැත';

  @override
  String get coShare => 'බෙදාගන්න';

  @override
  String get coWhatsApp => 'WhatsApp වෙත යවන්න';

  @override
  String get coNewSale => 'නව විකුණුමක්';

  @override
  String get coDone => 'අවසන්';

  @override
  String get coPickEmpty => 'තෝරා ගැනීමට කිසිවක් නැත.';

  @override
  String get profileEmail => 'ඊමේල්';

  @override
  String get profileRole => 'භූමිකාව';

  @override
  String get profileBusinesses => 'මගේ ව්‍යාපාර';

  @override
  String get profileCurrent => 'දැනට';

  @override
  String get profileSwitchTitle => 'ව්‍යාපාරය මාරු කරන්නද?';

  @override
  String profileSwitchMessage(String name) {
    return 'ඔබට $name හි දත්ත පෙනේ.';
  }

  @override
  String get profileSwitch => 'මාරු කරන්න';

  @override
  String get profileLogoutConfirm => 'මෙම දුරකථනයෙන් ඉවත් වෙනවාද?';

  @override
  String get profileLoadFailed => 'ඔබේ පැතිකඩ පූරණය කළ නොහැක.';

  @override
  String get notifTitle => 'දැනුම්දීම්';

  @override
  String get notifNone => 'දැනුම්දීම් නැත';

  @override
  String get notifNoneMessage => 'ඔබ සියල්ල බලා අවසන්.';

  @override
  String get notifMarkAll => 'සියල්ල කියවූ ලෙස සලකුණු කරන්න';

  @override
  String get packagesTitle => 'පැකේජ';

  @override
  String get packagesCurrent => 'ඔබේ සැලැස්ම';

  @override
  String get packagesMonthly => 'මාසික';

  @override
  String get packagesYearly => 'වාර්ෂික';

  @override
  String get packagesPerMonth => 'මසකට';

  @override
  String get packagesPerYear => 'වසරකට';

  @override
  String get packagesPopular => 'ජනප්‍රිය';

  @override
  String get packagesRequest => 'උසස් කිරීමට ඉල්ලන්න';

  @override
  String get packagesRequestSent => 'ඉල්ලීම යැවිණි. අපි ඔබව සම්බන්ධ කරගනිමු.';

  @override
  String get packagesNone => 'සැලසුම් නැත';

  @override
  String get packagesNotes => 'අපට සටහනක් (විකල්ප)';

  @override
  String get settingsGeneral => 'සාමාන්‍ය සැකසුම්';

  @override
  String get settingsGeneralSub =>
      'සැලෝන් පැතිකඩ, විවෘත වේලාවන්, මුදල් ඒකකය, බදු අනුපාත සහ කලාපීය ආකෘතිය.';

  @override
  String get settingsCategories => 'වර්ග සැකසුම්';

  @override
  String get settingsCategoriesSub => 'නිෂ්පාදන සහ සේවා වර්ග කළමනාකරණය කරන්න.';

  @override
  String get settingsReferrals => 'යොමු කිරීම් සහ ත්‍යාග';

  @override
  String get settingsReferralsSub =>
      'ඔබේ යොමු කේතය බෙදාගෙන, වෙනත් සැලෝන් ආරාධනා කර නොමිලේ මාසික දායකත්ව ලබාගන්න.';

  @override
  String get settingsSalonName => 'සැලෝන් ව්‍යාපාර නම';

  @override
  String get settingsAddress => 'ලිපිනය / ශාඛාව';

  @override
  String get settingsTaxRate => 'සේවා බද්ද (%)';

  @override
  String get settingsTaxNote =>
      'සුරැකේ, නමුත් POS Terminal බදු එකතු නොකරයි (වෙබ් එක මෙන්).';

  @override
  String get settingsOpening => 'සාමාන්‍ය විවෘත වේලාව';

  @override
  String get settingsClosing => 'සාමාන්‍ය වසන වේලාව';

  @override
  String get categoriesService => 'සේවා කාණ්ඩ';

  @override
  String get categoriesProduct => 'නිෂ්පාදන කාණ්ඩ';

  @override
  String get categoriesExpense => 'වියදම් කාණ්ඩ';

  @override
  String get categoryAdd => 'කාණ්ඩයක් එක් කරන්න';

  @override
  String get categoryEdit => 'කාණ්ඩය සංස්කරණය';

  @override
  String get categoryLabel => 'කාණ්ඩයේ නම';

  @override
  String get categoryNoneYet => 'තවම කාණ්ඩ නැත';

  @override
  String get referralCode => 'ඔබේ නිර්දේශ කේතය';

  @override
  String get coPickApptTitle => 'විවෘත වෙන්කිරීම්';

  @override
  String get coNoOpenAppts => 'ගෙවීමට ඉතිරි වෙන්කිරීම් නැත.';

  @override
  String get coClearAppt => 'වෙන්කිරීම ඉවත් කරන්න';

  @override
  String get settingsBusinessHours => 'වැඩ කරන වේලාවන්';

  @override
  String get settingsClosed => 'වසා ඇත';

  @override
  String get settingsCurrency => 'මුදල් ඒකකය';

  @override
  String get settingsTimeZone => 'වේලා කලාපය';

  @override
  String get servicePopular => 'ජනප්‍රිය';

  @override
  String customerVisitCount(int n) {
    return '$n වතාවක්';
  }

  @override
  String get apptStatToday => 'අද';

  @override
  String get apptStatTotal => 'මුළු';

  @override
  String get apptStatUpcoming => 'ඉදිරියට';

  @override
  String get apptStatCancelled => 'අවලංගු';

  @override
  String get productStatTotal => 'මුළු නිෂ්පාදන';

  @override
  String get productStatActive => 'සක්‍රිය';

  @override
  String get productStatLow => 'අඩු තොග';

  @override
  String get productStatOut => 'තොග නැත';

  @override
  String notifTabAll(String n) {
    return 'සියල්ල ($n)';
  }

  @override
  String notifTabUnread(String n) {
    return 'නොකියවූ ($n)';
  }

  @override
  String get notifNoUnread => 'නොකියවූ දැනුම්දීම් නැත';

  @override
  String get settingsSharedWeb => 'හවුල් වෙබ් අඩවිය';

  @override
  String get settingsSharedWebSub =>
      'පොදු සැලෝන් වෙන්කිරීම් වෙබ් අඩවිය, slug, තේමාව, වෙන්කිරීම් නීති සහ SEO.';

  @override
  String get sharedWebPublished => 'පල කර ඇත';

  @override
  String get sharedWebDraft => 'පල කර නැත';

  @override
  String get sharedWebLinkCopied => 'සබැඳිය පිටපත් කළා';

  @override
  String get pressBackAgainToExit => 'ඉවත් වීමට නැවත back ඔබන්න';

  @override
  String get serverSlowWait => 'Server එක මන්දගාමීයි, කරුණාකර රැඳී සිටින්න…';

  @override
  String get sharedWebStoreLink => 'පොදු වෙළඳසැල් සබැඳිය';

  @override
  String get sharedWebCopyLink => 'සබැඳිය පිටපත් කරන්න';

  @override
  String get sharedWebLinkDraftHint =>
      'පිටුව publish කළාට පසු මෙම සබැඳිය ක්‍රියා කරයි.';

  @override
  String get sharedWebPublish => 'පල කරන්න';

  @override
  String get sharedWebUnpublish => 'පල කිරීම නවත්වන්න';

  @override
  String get sharedWebShow => 'පිටුවේ පෙන්වන්න';

  @override
  String get sharedWebShowPrices => 'මිල පෙන්වන්න';

  @override
  String get sharedWebOnlineBooking => 'ඔන්ලයින් වෙන්කිරීම් ඉඩ දෙන්න';

  @override
  String get sharedWebNeedsApproval => 'වෙන්කිරීම් අනුමත කළ යුතුයි';

  @override
  String get sharedWebDescription => 'විස්තරය';

  @override
  String get coTabProducts => 'නිෂ්පාදන';

  @override
  String get coTabServices => 'සේවා';

  @override
  String get packagesSwitch => 'මේ package එකට මාරු වන්න';

  @override
  String get bioOfferTitle => 'ජෛවමිතික පිවිසුම සක්‍රිය කරන්නද?';

  @override
  String get bioOfferMessage =>
      'ඊළඟ වතාවේ ඇඟිලි සලකුණ හෝ මුහුණ මගින් යෙදුම විවෘත කරන්න. ඔබගේ මුරපදය මෙම දුරකථනයේ කිසිවිටක ගබඩා නොවේ.';

  @override
  String get bioEnable => 'සක්‍රිය කරන්න';

  @override
  String get bioNotNow => 'දැන් නොවේ';

  @override
  String get bioSwitchTitle => 'ජෛවමිතික පිවිසුම';

  @override
  String get bioSwitchSub => 'ඇඟිලි සලකුණ හෝ මුහුණින් අගුළු හරින්න';

  @override
  String get bioReasonEnable => 'ජෛවමිතික පිවිසුම සක්‍රිය කිරීමට තහවුරු කරන්න';

  @override
  String get bioReasonUnlock => 'Salora POS අගුළු හරින්න';

  @override
  String get unlockTitle => 'යෙදුම අගුළු දමා ඇත';

  @override
  String get unlockSubtitle => 'ඉදිරියට යාමට ඇඟිලි සලකුණ හෝ මුහුණ භාවිතා කරන්න';

  @override
  String get unlockFailed => 'තහවුරු කළ නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get unlockButton => 'අගුළු හරින්න';

  @override
  String get unlockUsePassword => 'මුරපදය භාවිතා කරන්න';

  @override
  String get coSharePdf => 'PDF බෙදාගන්න';

  @override
  String get coCategoryAll => 'සියල්ල';

  @override
  String get coCashFull => 'මුළු මුදල - Cash';

  @override
  String get coCardFull => 'මුළු මුදල - Card';

  @override
  String get errScreenTitle => 'මෙම කොටස පෙන්විය නොහැකි විය';

  @override
  String get errScreenBody =>
      'යම් දෝෂයක් සිදු විය. ආපසු ගොස් නැවත උත්සාහ කරන්න.';

  @override
  String get limitStaff => 'කාර්ය මණ්ඩල සීමාව';

  @override
  String get limitServices => 'සේවා';

  @override
  String get limitProducts => 'නිෂ්පාදන';

  @override
  String get planLockedTitle => 'පැකේජය උසස් කළ යුතුයි';

  @override
  String get planLockedBody => 'ඔබගේ වත්මන් පැකේජයට මෙම පහසුකම ඇතුළත් නැහැ.';

  @override
  String get planUpgradeButton => 'පැකේජය උසස් කරන්න';

  @override
  String get settingsStaff => 'කාර්ය මණ්ඩල සැකසුම්';

  @override
  String get settingsStaffSub =>
      'කාර්ය මණ්ඩල භූමිකා අවසර, POS ප්‍රවේශය, පිවිසුම් ප්‍රතිපත්ති සහ සේවා වේලා නීති.';

  @override
  String get settingsLayout => 'පිරිසැලසුම් සැකසුම්';

  @override
  String get settingsLayoutSub =>
      'POS රිසිට්පත් ආකෘති, ඉන්වොයිස් සන්නාමකරණය සහ මුද්‍රණ පිරිසැලසුම්.';

  @override
  String get settingsNotifications => 'දැනුම්දීම් සැකසුම්';

  @override
  String get settingsNotificationsSub =>
      'SMS සිහිකැඳවීම්, වෙන්කිරීම් තහවුරු කිරීම්, පාරිභෝගික දැනුම්දීම් සහ ඊමේල්.';

  @override
  String get settingsSecurity => 'ආරක්ෂාව';

  @override
  String get settingsSecuritySub =>
      'මෙම දුරකථනයේ biometric login සහ ස්වයං-අගුලු වේලාව.';

  @override
  String get settingsResetDefaults => 'පෙරනිමි වෙත යළි සකසන්න';

  @override
  String get settingsResetConfirm =>
      'මෙම සැකසුම් මුල් අගයන්ට යළි සකසන්නද? දැනට ඇති අගයන් වෙනස් වේ.';

  @override
  String get layoutSave => 'පිරිසැලසුම සුරකින්න';

  @override
  String get layoutTemplate => 'ඉන්වොයිස් ආකෘතිය';

  @override
  String get templateModern => 'නවීන';

  @override
  String get templateThermal => 'තාප (Thermal)';

  @override
  String get templateLuxury => 'සුඛෝපභෝගී';

  @override
  String get layoutCompact => 'සංක්ෂිප්ත වගු පේළි';

  @override
  String get layoutShowLogo => 'ඉන්වොයිස් මුදුනේ සැලෝන් ලාංඡනය මුද්‍රණය කරන්න';

  @override
  String get layoutShowStylist => 'රිසිට්පතේ ස්ටයිලිස්ට් නම පෙන්වන්න';

  @override
  String get layoutShowDuration => 'රිසිට්පත් අයිතමවල කාලසීමාව පෙන්වන්න';

  @override
  String get layoutHeader => 'රිසිට්පතේ ඉහළ සටහන';

  @override
  String get layoutFooter => 'රිසිට්පතේ පහළ සටහන / සමාජ මාධ්‍ය';

  @override
  String get nsSave => 'දැනුම්දීම් සැකසුම් සුරකින්න';

  @override
  String get nsInAppSection => 'යෙදුම තුළ දැනුම්දීම්';

  @override
  String get nsInAppAppointments => 'වෙන්කිරීම්';

  @override
  String get nsInAppLowStock => 'අඩු තොග';

  @override
  String get nsInAppPayments => 'ගෙවීම්';

  @override
  String get nsCustomerSection => 'පාරිභෝගික පණිවිඩ';

  @override
  String get nsBookingSms => 'වෙන්කිරීම් තහවුරු SMS යවන්න';

  @override
  String get nsReminderSms => 'වෙන්කිරීම් සිහිකැඳවීම් SMS යවන්න';

  @override
  String get nsReminderTiming => 'සිහිකැඳවීමේ වේලාව';

  @override
  String nsHoursBefore(int h) {
    return 'පැය $h කට පෙර';
  }

  @override
  String get nsWhatsapp => 'WhatsApp සෘජු බෙදාගැනීම් සබැඳි සක්‍රීය කරන්න';

  @override
  String get nsEmailSection => 'ඊමේල්';

  @override
  String get nsLowStockEmail => 'අඩු තොග නිෂ්පාදන ඊමේල් ඇඟවීම්';

  @override
  String get nsManagerEmail => 'කළමනාකරුගේ දැනුම්දීම් ඊමේල්';

  @override
  String get ssRoles => 'කාර්ය මණ්ඩල භූමිකා';

  @override
  String get ssMatrix => 'අවසර වගුව';

  @override
  String get ssPolicies => 'පිවිසුම් සහ වේලා ප්‍රතිපත්ති';

  @override
  String get roleAdd => 'භූමිකාවක් එක් කරන්න';

  @override
  String get roleEdit => 'භූමිකාව සංස්කරණය';

  @override
  String get roleName => 'භූමිකාවේ නම';

  @override
  String get roleDescription => 'විස්තරය';

  @override
  String get roleDeleteConfirm =>
      'මෙම භූමිකාව මකන්නද? එය භාවිතා කරන කාර්ය මණ්ඩලයට ප්‍රවේශය අහිමි විය හැක.';

  @override
  String get roleNone => 'තවම භූමිකා නැත';

  @override
  String get roleBuiltIn => 'ඇතුළත් කළ';

  @override
  String get ssPickRole => 'භූමිකාවක් තෝරන්න';

  @override
  String get ssSelectAll => 'සියල්ල තෝරන්න';

  @override
  String get ssDeselectAll => 'සියල්ල ඉවත් කරන්න';

  @override
  String get ssSavePermissions => 'අවසර සුරකින්න';

  @override
  String get pgAppointments => 'වෙන්කිරීම්';

  @override
  String get pgPos => 'POS සහ ගෙවීම්';

  @override
  String get pgInventory => 'තොග සහ සේවා';

  @override
  String get pgCustomers => 'පාරිභෝගික සහ මූල්‍ය';

  @override
  String get permViewAppointments => 'වෙන්කිරීම් බලන්න';

  @override
  String get permCreateAppointments => 'වෙන්කිරීම් සාදන්න';

  @override
  String get permEditCancelAppointments => 'වෙන්කිරීම් සංස්කරණ / අවලංගු';

  @override
  String get permCheckoutAppointments => 'වෙන්කිරීම් ගෙවීම';

  @override
  String get permAccessPosCheckout => 'POS ගෙවීම් භාවිතය';

  @override
  String get permApplyDiscounts => 'වට්ටම් යොදන්න';

  @override
  String get permProcessRefunds => 'ආපසු ගෙවීම්';

  @override
  String get permReprintReceipts => 'රිසිට්පත් නැවත මුද්‍රණය';

  @override
  String get permViewProducts => 'නිෂ්පාදන බලන්න';

  @override
  String get permManageInventory => 'තොග කළමනාකරණය';

  @override
  String get permManageServices => 'සේවා කළමනාකරණය';

  @override
  String get permViewCustomers => 'පාරිභෝගිකයන් බලන්න';

  @override
  String get permManageCustomers => 'පාරිභෝගික කළමනාකරණය';

  @override
  String get permViewFinancialLedger => 'මූල්‍ය ලෙජරය බලන්න';

  @override
  String get permManageStaff => 'කාර්ය මණ්ඩලය සහ සැකසුම්';

  @override
  String get ssPoliciesLocalNote =>
      'මෙම ප්‍රතිපත්ති සුරැකෙන්නේ මෙම දුරකථනයේ පමණි. තවම බලාත්මක නොවේ.';

  @override
  String get ssPoliciesHint =>
      'වෙබ් එකේ මෙන්ම: මේවා ඔබේ කණ්ඩායමට සිහිකැඳවීම් පමණි.';

  @override
  String get polRequirePin => 'ගෙවීම් සඳහා කාර්ය මණ්ඩල PIN අවශ්‍යයි';

  @override
  String get polAutoLogout => 'අක්‍රිය වූ පසු ස්වයංක්‍රීය පිටවීම (මිනිත්තු)';

  @override
  String get polWorkingHours => 'සේවා වේලාවට පමණක් පිවිසීම';

  @override
  String get polOwnBookings => 'කාර්ය මණ්ඩලයට තමන්ගේ වෙන්කිරීම් පමණක්';

  @override
  String get polAutoAssign => 'Walk-in ස්වයංක්‍රීයව පවරන්න';

  @override
  String get polEnforceBreaks => 'විවේක කාලසටහන බලාත්මක කරන්න';

  @override
  String get polBreakMinutes => 'අනිවාර්ය විවේක කාලය (මිනිත්තු)';

  @override
  String get polSave => 'කාර්ය මණ්ඩල ප්‍රතිපත්ති සුරකින්න';

  @override
  String get secIdleTitle => 'අක්‍රිය වූ පසු ස්වයංක්‍රීය අගුළු';

  @override
  String secMinutes(int m) {
    return 'මිනිත්තු $m';
  }

  @override
  String get secIdleHint =>
      'ඇඟිලි සලකුණු පිවිසුම සක්‍රීය නම් යෙදුම අගුළු වේ; නැතිනම් ඔබ පිටවේ.';

  @override
  String get logoUpload => 'ලාංඡනය උඩුගත කරන්න';

  @override
  String get logoRemove => 'ලාංඡනය ඉවත් කරන්න';

  @override
  String get logoRemoveConfirm => 'සැලෝන් ලාංඡනය ඉවත් කරන්නද?';

  @override
  String get logoInvalid =>
      '5 MB දක්වා PNG, JPG, WEBP හෝ GIF රූපයක් භාවිත කරන්න.';

  @override
  String get notifClearAll => 'සියල්ල මකන්න';

  @override
  String get notifClearConfirm => 'සියලු දැනුම්දීම් ඉවත් කරන්නද?';

  @override
  String get notifView => 'බලන්න';

  @override
  String get platformMaintenance => 'සැලසුම් කළ නඩත්තුවක් සිදු වෙමින් පවතී.';

  @override
  String get shareCatalog => 'බෙදාගන්න';

  @override
  String get shareCopied => 'සබැඳිය පිටපත් කළා';

  @override
  String get shareNoSlug => 'පළමුව සැකසුම් තුළ Shared Web සකසන්න.';

  @override
  String get commonView => 'බලන්න';

  @override
  String get coWalkInTitle => 'Walk-in පාරිභෝගිකයා';

  @override
  String get coWalkInBody => 'Appointment එකක් නැතිව අලුත් විකුණුමක්.';

  @override
  String get coLoadAppointment => 'Appointment එකක් ගන්න';

  @override
  String get coApptLoaded => 'Appointment එක ගත්තා';

  @override
  String get coSearchProducts => 'භාණ්ඩ හෝ SKU සොයන්න';

  @override
  String get coSearchServices => 'සේවා සොයන්න';

  @override
  String coSku(Object sku) {
    return 'SKU: $sku';
  }

  @override
  String get coAddToCart => '+ එකතු කරන්න';

  @override
  String get coShowMore => 'තව පෙන්වන්න';

  @override
  String get coCart => 'කරත්තය';

  @override
  String get coCartEmpty => 'කරත්තය හිස්. ඉහළින් භාණ්ඩ හෝ සේවා එකතු කරන්න.';

  @override
  String get coCustomerDetails => 'පාරිභෝගික විස්තර';

  @override
  String get coClientName => 'පාරිභෝගික නම (අත්‍යවශ්‍ය නැත)';

  @override
  String get coWhatsAppPhone => 'දුරකථන අංකය (WhatsApp රිසිට්පත සඳහා)';

  @override
  String get coBillingBreakdown => 'බිල්පත් විස්තරය';

  @override
  String get coPayments => 'ගෙවීම්';

  @override
  String get coPaymentMethod => 'ගෙවීමේ ක්‍රමය';

  @override
  String get coTotalPaid => 'ගෙවූ මුළු මුදල';

  @override
  String get coResetPos => 'POS යළි සකසන්න';

  @override
  String get coResetConfirm => 'කරත්තය හිස් කර අලුත් විකුණුමක් අරඹන්නද?';

  @override
  String get coNoProductsInCategory => 'මෙම කාණ්ඩයේ භාණ්ඩ නැත.';

  @override
  String coNoServicesMatch(Object q) {
    return '\"$q\" ට ගැළපෙන සේවා නැත.';
  }

  @override
  String coNoProductsMatch(Object q) {
    return '\"$q\" ට ගැළපෙන භාණ්ඩ නැත.';
  }

  @override
  String coAdded(Object name) {
    return 'එකතු කළා: $name';
  }

  @override
  String get coMethodCash => 'මුදල්';

  @override
  String get coMethodCard => 'ක්‍රෙඩිට්/ඩෙබිට් කාඩ්';

  @override
  String get coMethodBank => 'බැංකු මාරුව';

  @override
  String get coMethodDigital => 'ඩිජිටල්/QR';

  @override
  String get gsTabProfile => 'සැලෝන් පැතිකඩ';

  @override
  String get gsTabFinancial => 'මූල්‍ය සහ කලාපීය';

  @override
  String get gsTabOperations => 'දෛනික මෙහෙයුම්';

  @override
  String get gsPhone => 'නිල දුරකථන අංකය';

  @override
  String get gsEmail => 'සම්බන්ධතා ඊමේල්';

  @override
  String get settingsSaved => 'සැකසුම් සුරැකුණා!';

  @override
  String get gsLogo => 'සැලෝන් ලාංඡනය';

  @override
  String get logoHint => 'PNG, JPG, WEBP හෝ GIF, උපරිම 5 MB.';

  @override
  String get logoUploaded => 'ලාංඡනය උඩුගත කළා';

  @override
  String get logoRemoved => 'ලාංඡනය ඉවත් කළා';

  @override
  String get gsLanguageNote => 'මෙම දුරකථනයේ app භාෂාවත් වෙනස් කරයි.';

  @override
  String get settingsAppearance => 'පෙනුම';

  @override
  String get themeLight => 'ආලෝක';

  @override
  String get themeDark => 'අඳුරු';

  @override
  String get themeSystem => 'පද්ධතිය';

  @override
  String get settingsAppOnly => 'මෙම දුරකථනය';

  @override
  String get commonFixErrors => 'සලකුණු කළ ක්ෂේත්‍ර නිවැරදි කරන්න.';

  @override
  String get catTabProduct => 'භාණ්ඩ';

  @override
  String get catTabService => 'සේවා';

  @override
  String get catTabExpense => 'වියදම්';

  @override
  String categoryItems(Object n) {
    return 'අයිතම $n';
  }

  @override
  String get refShareTitle => 'ඔබේ කේතය බෙදාගන්න';

  @override
  String get refCopy => 'කේතය පිටපත් කරන්න';

  @override
  String get refCopied => 'කේතය පිටපත් කළා';

  @override
  String get refWhatsApp => 'WhatsApp හරහා ආරාධනා කරන්න';

  @override
  String refInviteText(Object code, Object link) {
    return 'මම භාවිත කරන සැලෝන් POS එක Salora ට එක්වන්න. මගේ යොමු කේතය $code සමඟ ලියාපදිංචි වුණොත් අපි දෙදෙනාටම ත්‍යාග ලැබේ. $link';
  }

  @override
  String get refTotal => 'මුළු යොමු කිරීම්';

  @override
  String get refSuccessful => 'සාර්ථක සක්‍රිය කිරීම්';

  @override
  String get refRewards => 'ලැබූ ත්‍යාග';

  @override
  String get refHowTitle => 'යොමු කිරීමේ වැඩසටහන ක්‍රියා කරන ආකාරය';

  @override
  String get refStep1 => 'ඔබේ කේතය බෙදාගන්න';

  @override
  String get refStep1Body => 'ඔබේ යොමු කේතය වෙනත් සැලෝන් හිමිකරුවන්ට යවන්න.';

  @override
  String get refStep2 => 'ඔවුන් ලියාපදිංචි වේ';

  @override
  String get refStep2Body =>
      'ඔවුන් ඔබේ කේතය භාවිතයෙන් Salora වෙත ලියාපදිංචි වේ.';

  @override
  String get refStep3 => 'දෙදෙනාටම ත්‍යාග';

  @override
  String get refStep3Body =>
      'ඔවුන්ගේ ගිණුම සක්‍රිය වූ විට ඔබ දෙදෙනාටම නොමිලේ දායක කාලය ලැබේ.';

  @override
  String get refHistory => 'යොමු කළ සැලෝන් ඉතිහාසය';

  @override
  String get refNoneYet => 'තවම යොමු කිරීම් නැත';

  @override
  String get sharedWebSeoTitle => 'SEO මාතෘකාව';

  @override
  String get sharedWebSeoDesc => 'SEO විස්තරය';

  @override
  String errorServer(Object code) {
    return 'සේවාදායකයේ ගැටලුවක් (දෝෂය $code). කරුණාකර පසුව උත්සාහ කරන්න.';
  }

  @override
  String roleStaffCount(Object n) {
    return 'කාර්ය මණ්ඩලය $n';
  }

  @override
  String get loginForbidden =>
      'ඔබේ ගිණුමට පද්ධතියට පිවිසීමට අවසර නැත. කරුණාකර සැලෝන් හිමිකරු අමතන්න.';

  @override
  String get sessionExpired =>
      'ඔබේ සැසිය කල් ඉකුත් විය. කරුණාකර නැවත පිවිසෙන්න.';

  @override
  String get bioNotSetUp =>
      'මෙම දුරකථනයේ ඇඟිලි සලකුණක් හෝ මුහුණක් සකසා නැත. biometric login භාවිතයට දුරකථන Settings වල එකක් එකතු කරන්න.';

  @override
  String get navDashboardShort => 'මුල් පිටුව';

  @override
  String get navAppointmentsShort => 'හමුවීම්';

  @override
  String get navPosShort => 'POS';

  @override
  String get navProductsShort => 'භාණ්ඩ';

  @override
  String get resetTitle => 'මුරපදය යළි සකසන්න';

  @override
  String resetStep(Object n) {
    return 'පියවර $n / 3';
  }

  @override
  String get resetEmailHint =>
      'ඔබේ ගිණුමේ ඊමේල් ලිපිනය දෙන්න. අංක 6 ක කේතයක් එවනු ලැබේ.';

  @override
  String resetCodeHint(Object email) {
    return '$email වෙත එවූ අංක 6 කේතය දෙන්න.';
  }

  @override
  String get resetCode => 'අංක 6 කේතය';

  @override
  String get resetCodeInvalid => 'අංක 6 ම දෙන්න.';

  @override
  String get resetResend => 'කේතය නැවත යවන්න';

  @override
  String resetResendIn(Object s) {
    return 'තත්පර $s කින් නැවත යවන්න';
  }

  @override
  String get resetResent => 'අලුත් කේතයක් යැව්වා.';

  @override
  String get resetNewPassword => 'අලුත් මුරපදය';

  @override
  String get resetConfirmPassword => 'අලුත් මුරපදය තහවුරු කරන්න';

  @override
  String get resetPasswordMismatch => 'මුරපද ගැළපෙන්නේ නැත.';

  @override
  String get resetContinue => 'ඉදිරියට';

  @override
  String get resetSave => 'අලුත් මුරපදය සුරකින්න';

  @override
  String get resetDone => 'මුරපදය වෙනස් කළා. අලුත් මුරපදයෙන් පිවිසෙන්න.';

  @override
  String get errorTimeout =>
      'සර්වරය පිළිතුරු දීමට ප්‍රමාදයි. මොහොතකින් නැවත උත්සාහ කරන්න.';

  @override
  String get passwordShow => 'මුරපදය පෙන්වන්න';

  @override
  String get passwordHide => 'මුරපදය සඟවන්න';

  @override
  String get passwordTooShort => 'මුරපදයේ අවම වශයෙන් අකුරු 6ක් තිබිය යුතුයි.';

  @override
  String get registerTitle => 'සැලූන් ගිණුමක් සාදන්න';

  @override
  String get registerStepOwner => 'හිමිකරුගේ විස්තර';

  @override
  String get registerStepOtp => 'OTP තහවුරු කිරීම';

  @override
  String get registerStepSalon => 'සැලූන් විස්තර';

  @override
  String get registerStepDone => 'සම්පූර්ණයි';

  @override
  String registerStepOf(Object n, Object name) {
    return 'පියවර 4න් $n: $name';
  }

  @override
  String get registerOwnerTitle => 'හිමිකරුගේ විස්තර';

  @override
  String get registerOwnerSubtitle =>
      'ඔබේ සැලූන් ලියාපදිංචි කිරීමට හිමිකරුගේ විස්තර ඇතුළත් කරන්න';

  @override
  String get registerFullName => 'සම්පූර්ණ නම';

  @override
  String get registerFullNameHint => 'උදා. කසුන් පෙරේරා';

  @override
  String get registerFullNameError => 'කරුණාකර ඔබේ සම්පූර්ණ නම ඇතුළත් කරන්න.';

  @override
  String get registerEmail => 'ඊමේල් ලිපිනය';

  @override
  String get registerMobile => 'ජංගම දුරකථනය';

  @override
  String get registerConfirmPassword => 'මුරපදය තහවුරු කරන්න';

  @override
  String get registerReferral => 'යොමු කේතය';

  @override
  String get registerReferralHint => 'උදා. GLAM-7X9K2';

  @override
  String get registerReferralChecking => 'කේතය පරීක්ෂා කරමින්…';

  @override
  String registerReferredBy(Object name) {
    return '$name විසින් යොමු කළා';
  }

  @override
  String get registerPartnerSalon => 'හවුල්කාර සැලූනය';

  @override
  String get registerReferralBonus => 'ප්‍රසාදය එකතු කළා';

  @override
  String get registerReferralNotFound =>
      'යොමු කේතය හමු නොවුණා. කේතයක් නැතිව ඉදිරියට යා හැක.';

  @override
  String get registerTerms =>
      'සේවා කොන්දේසි සහ රහස්‍යතා ප්‍රතිපත්තියට මම එකඟ වෙමි.';

  @override
  String get registerTermsError => 'කරුණාකර සේවා කොන්දේසිවලට එකඟ වන්න.';

  @override
  String get registerContinueVerify => 'තහවුරු කිරීමට යන්න';

  @override
  String get registerSendingCode => 'කේතය යවමින්...';

  @override
  String get registerHaveAccount => 'දැනටමත් ගිණුමක් තිබේද?';

  @override
  String get registerSignIn => 'පිවිසෙන්න';

  @override
  String get registerOtpTitle => 'OTP තහවුරු කිරීම';

  @override
  String get registerOtpSubtitle =>
      'ඔබව තහවුරු කිරීමට යැවූ ඉලක්කම් 6 කේතය ඇතුළත් කරන්න';

  @override
  String get registerYourEmail => 'ඔබේ ඊමේල්';

  @override
  String get registerYourPhone => 'ඔබේ දුරකථනය';

  @override
  String get registerOtpLabel => 'තහවුරු කිරීමේ කේතය';

  @override
  String get registerVerify => 'තහවුරු කර ඉදිරියට';

  @override
  String get registerVerifying => 'තහවුරු කරමින්...';

  @override
  String get registerEditDetails => 'විස්තර වෙනස් කරන්න';

  @override
  String get registerResend => 'කේතය නැවත යවන්න';

  @override
  String get registerSalonTitle => 'සැලූන් විස්තර';

  @override
  String get registerSalonSubtitle =>
      'ඔබේ සැලූනයේ ස්ථානය සහ මූලික විස්තර සකසන්න';

  @override
  String get registerSalonName => 'සැලූනයේ නම';

  @override
  String get registerSalonNameHint => 'උදා. Glamour Hair & Beauty Lounge';

  @override
  String get registerSalonNameError => 'කරුණාකර සැලූනයේ නම ඇතුළත් කරන්න.';

  @override
  String get registerSlug => 'පොදු සබැඳියේ නම';

  @override
  String get registerSlugChecking => 'සබැඳි නම පරීක්ෂා කරමින්…';

  @override
  String get registerSlugFree => 'මෙම සබැඳි නම ලබා ගත හැක.';

  @override
  String get registerSlugTaken =>
      'මෙම සබැඳි නම දැනටමත් භාවිතයේ ඇත. වෙනත් එකක් උත්සාහ කරන්න.';

  @override
  String get registerAddress => 'වීදි ලිපිනය';

  @override
  String get registerAddressHint => 'උදා. 45 ගාලු පාර, බම්බලපිටිය';

  @override
  String get registerAddressError =>
      'කරුණාකර සැලූනයේ වීදි ලිපිනය ඇතුළත් කරන්න.';

  @override
  String get registerCity => 'නගරය';

  @override
  String get registerCityError => 'කරුණාකර නගරය ඇතුළත් කරන්න.';

  @override
  String get registerDistrict => 'දිස්ත්‍රික්කය';

  @override
  String get registerSalonPhone => 'සැලූනයේ දුරකථනය';

  @override
  String get registerSalonEmail => 'සැලූනයේ ඊමේල්';

  @override
  String get registerComplete => 'ලියාපදිංචිය සම්පූර්ණ කරන්න';

  @override
  String get registerCreating => 'සැලූන් ගිණුම සාදමින්...';

  @override
  String get registerBack => 'ආපසු';

  @override
  String get registerDoneTitle => 'ලියාපදිංචිය සාර්ථකව අවසන්';

  @override
  String registerDoneSubtitle(Object salon) {
    return '$salon දැන් වෙන්කිරීම් සහ විකුණුම් සඳහා සූදානම්.';
  }

  @override
  String get registerAdmin => 'පරිපාලක';

  @override
  String get registerShareEarn => 'බෙදාගෙන නොමිලේ මාස ලබාගන්න';

  @override
  String get registerYourReferral => 'ඔබේ යොමු කේතය';

  @override
  String get registerLaunch => 'POS Dashboard විවෘත කරන්න';

  @override
  String get registerDiscardTitle => 'ලියාපදිංචිය අත්හරින්නද?';

  @override
  String get registerDiscardMessage => 'ඔබ ටයිප් කළ විස්තර නැති වේ.';

  @override
  String get registerDiscard => 'අත්හරින්න';

  @override
  String get phoneHint => 'උදා. 0711415147 හෝ 711415147';

  @override
  String get phoneRequired => 'දුරකථන අංකය අවශ්‍යයි.';

  @override
  String get phoneInvalid =>
      'වලංගු ශ්‍රී ලංකා අංකයක් ඇතුළත් කරන්න (උදා. 0711415147 හෝ 711415147).';

  @override
  String get navWebOrders => 'වෙබ් ඇණවුම්';

  @override
  String get orderAll => 'සියලු ඇණවුම්';

  @override
  String get orderPending => 'පොරොත්තුවෙන්';

  @override
  String get orderReady => 'ලබාගැනීමට සූදානම්';

  @override
  String get orderCompleted => 'සම්පූර්ණයි';

  @override
  String get orderCancelled => 'අවලංගුයි';

  @override
  String get orderStatTotal => 'මුළු ඇණවුම්';

  @override
  String get orderSearch => 'වෙබ් ඇණවුම් සොයන්න...';

  @override
  String get orderNone => 'වෙබ් ඇණවුම් හමු නොවුණා';

  @override
  String get orderNoneMessage =>
      'ඔබේ Share Web වෙළඳසැලෙන් පාරිභෝගිකයින් කරන ඇණවුම් මෙහි පෙනේ.';

  @override
  String orderItemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'අයිතම $count',
      one: 'අයිතම 1',
    );
    return '$_temp0';
  }

  @override
  String get orderMarkReady => 'සූදානම් ලෙස සලකුණු කරන්න';

  @override
  String get orderMarkReadyFull => 'ලබාගැනීමට සූදානම් ලෙස සලකුණු කරන්න';

  @override
  String get orderProceedCheckout => 'Checkout වෙත යන්න';

  @override
  String get orderPrintBill => 'බිල්පත මුද්‍රණය';

  @override
  String get orderPrintShare => 'බිල්පත මුද්‍රණය / බෙදාගන්න';

  @override
  String get orderCancel => 'ඇණවුම අවලංගු කරන්න';

  @override
  String orderCancelTitle(Object number) {
    return '#$number ඇණවුම අවලංගු කරන්නද?';
  }

  @override
  String get orderCancelMessage => 'පාරිභෝගිකයාගේ ඇණවුම අවලංගු ලෙස සලකුණු වේ.';

  @override
  String orderMarkedAs(Object number, Object status) {
    return '$number ඇණවුම $status ලෙස සලකුණු කළා.';
  }

  @override
  String orderTitle(Object number) {
    return 'ඇණවුම #$number';
  }

  @override
  String get orderCustomer => 'පාරිභෝගිකයා';

  @override
  String get orderTotalAmount => 'මුළු මුදල';

  @override
  String get orderPickupTitle => 'වෙබ් ඇණවුම් ලබාගැනීම';

  @override
  String orderItemsLoaded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'අයිතම $countක් කරත්තයට එක් කළා',
      one: 'අයිතම 1ක් කරත්තයට එක් කළා',
    );
    return '$_temp0';
  }

  @override
  String get orderSwitchWalkIn => 'Walk-in විකුණුමට මාරු වන්න';

  @override
  String orderAlreadyDone(Object number) {
    return 'වෙබ් ඇණවුම #$number දැනටමත් checkout කර අවසන්.';
  }

  @override
  String orderWasCancelled(Object number) {
    return 'වෙබ් ඇණවුම #$number අවලංගු කර ඇති නිසා checkout කළ නොහැක.';
  }

  @override
  String get notesTitle => 'ප්‍රතිකාර / අසාත්මිකතා සටහන්';

  @override
  String get notesHint =>
      'උදා. කොණ්ඩ සායමෙන් සුළු රතුවීම, සුවඳට අසාත්මිකයි, ඊළඟ වතාවේ සංවේදී සූත්‍රය භාවිත කරන්න...';

  @override
  String get notesPresetAllergy => 'අසාත්මිකතා ප්‍රතික්‍රියාවක් දැකගත්තා';

  @override
  String get notesPresetSensitive => 'සංවේදී හිස්කබල / සම';

  @override
  String get notesPresetAmmoniaFree => 'ඇමෝනියා රහිත සූත්‍රය භාවිත කරන්න';

  @override
  String get notesPresetPatchTest => 'ඊළඟ වතාවේ patch test අවශ්‍යයි';

  @override
  String apptScheduledRefuse(Object date) {
    return 'මෙම වෙන්කිරීම $date දිනට නියමයි. Checkout කිරීමට පෙර එය අද දිනට වෙනස් කරන්න.';
  }

  @override
  String apptScheduledOn(Object date) {
    return 'නියමිතයි ($date)';
  }

  @override
  String get calList => 'ලැයිස්තුව';

  @override
  String get calCalendar => 'දින දර්ශනය';

  @override
  String get calPrevMonth => 'පෙර මාසය';

  @override
  String get calNextMonth => 'ඊළඟ මාසය';

  @override
  String get calToday => 'අද';

  @override
  String calMonthTotal(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'මේ මාසයේ වෙන්කිරීම් $count',
      one: 'මේ මාසයේ වෙන්කිරීම් 1',
      zero: 'මේ මාසයේ වෙන්කිරීම් නැත',
    );
    return '$_temp0';
  }

  @override
  String calCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'වෙන්කිරීම් $count',
      one: 'වෙන්කිරීම් 1',
      zero: 'වෙන්කිරීම් නැත',
    );
    return '$_temp0';
  }

  @override
  String get calNoAppointments => 'මේ දිනයේ වෙන්කිරීම් නැත.';

  @override
  String get searchBy => 'සොයන්නේ';

  @override
  String get searchFieldAll => 'සියලු ක්ෂේත්‍ර';

  @override
  String get searchFieldOrderId => 'ඇණවුම් අංකය';

  @override
  String get searchFieldClient => 'පාරිභෝගික නම';

  @override
  String get searchFieldService => 'සේවාව';

  @override
  String get searchFieldSpecialist => 'විශේෂඥයා';

  @override
  String get apptPrint => 'බිල්පත මුද්‍රණය / බෙදාගන්න';

  @override
  String get customerSortRecent => 'මෑත';

  @override
  String get customerSortVisits => 'පැමිණීම්';

  @override
  String get customerSortSpent => 'වියදම';

  @override
  String get customerSortName => 'නම';

  @override
  String get commonSortBy => 'පිළිවෙළ';

  @override
  String customerAlso(Object names) {
    return 'තවද: $names';
  }

  @override
  String get customerAlsoKnownAs => 'මෙලෙසද සුරැකී ඇත';

  @override
  String get searchTitle => 'සොයන්න';

  @override
  String get searchHint => 'වෙන්කිරීම්, පාරිභෝගිකයින්, ඇණවුම් සොයන්න…';

  @override
  String get searchClear => 'සෙවීම මකන්න';

  @override
  String get searchQuickPages => 'ඉක්මන් පිටු';

  @override
  String get searchMinChars => 'සෙවීමට අවම අකුරු 2ක් ටයිප් කරන්න.';

  @override
  String searchNoResults(Object query) {
    return '\"$query\" සඳහා ප්‍රතිඵල නැත.';
  }

  @override
  String get dashLowStockTitle => 'අඩු තොග අනතුරු ඇඟවීම';

  @override
  String dashLowStockBody(Object low, Object out) {
    return 'අඩු $low · අවසන් $out. නැවත පිරවීමට තට්ටු කරන්න.';
  }

  @override
  String apptConflict(String staff, String time, String number) {
    return '$staff ට $time ට දැනටමත් වෙන්කිරීමක් ඇත ($number). වෙනත් වේලාවක් හෝ සේවකයෙක් තෝරන්න.';
  }

  @override
  String loginLockedMinutes(String time) {
    return 'උත්සාහ වැඩියි. විනාඩි $time කින් නැවත උත්සාහ කරන්න.';
  }

  @override
  String loginLockedSeconds(String seconds) {
    return 'උත්සාහ වැඩියි. තත්පර $seconds කින් නැවත උත්සාහ කරන්න.';
  }

  @override
  String get accountDeleteButton => 'මගේ ගිණුම මකන්න';

  @override
  String get accountDeleteTitle => 'ඔබේ ගිණුම මකන්නද?';

  @override
  String get accountDeleteMessage =>
      'මෙයින් ඔබේ Salora POS ගිණුම සදහටම මැකේ. ඔබ log out වන අතර මෙම ගිණුමෙන් නැවත log in වීමට නොහැක. තහවුරු කිරීමට මුරපදය ඇතුළත් කරන්න.';

  @override
  String get accountDeleteConfirm => 'ගිණුම මකන්න';

  @override
  String get accountDeletePasswordRequired => 'මුරපදය ඇතුළත් කරන්න';

  @override
  String get accountDeleteUnavailable =>
      'ගිණුම් මැකීම තවම server එකේ නැත. පසුව නැවත උත්සාහ කරන්න.';

  @override
  String get accountDeleteFailed =>
      'ගිණුම මැකීමට නොහැකි විය. මුරපදය සහ internet පරීක්ෂා කර නැවත උත්සාහ කරන්න.';

  @override
  String get accountDeleteDone => 'ඔබේ ගිණුම මකා දැමිණි';

  @override
  String get rootWarningTitle => 'Root කළ දුරකථනයක්';

  @override
  String get rootWarningMessage =>
      'මෙම දුරකථනය root කර ඇත. ඔබේ salon දත්ත අඩු ආරක්ෂිත විය හැක. App එක දිගටම වැඩ කරයි.';

  @override
  String get rootWarningOk => 'මට තේරුණා';

  @override
  String get busyPleaseWait => 'ගෙවීම සිදු වෙමින් පවතී. කරුණාකර රැඳී සිටින්න.';

  @override
  String get coQtyLess => 'එකක් අඩු කරන්න';

  @override
  String get coQtyMore => 'එකක් වැඩි කරන්න';

  @override
  String get coQtyRemove => 'කරත්තයෙන් ඉවත් කරන්න';

  @override
  String get coOfflineSaleNote =>
      'අන්තර්ජාලය නැත. මෙම බිල්පත දුරකථනයේ සුරැකී, අන්තර්ජාලය ආ විට ස්වයංක්‍රීයව යවනු ලැබේ.';

  @override
  String coOfflineReceiptNote(String number) {
    return 'Offline බිල්පත $number. අන්තර්ජාලය ආ විට එය ස්වයංක්‍රීයව server එකට යවනු ලැබේ.';
  }

  @override
  String get syncTitle => 'Offline බිල්පත්';

  @override
  String syncButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'offline බිල්පත් $count',
      one: 'offline බිල්පත් 1',
    );
    return '$_temp0';
  }

  @override
  String syncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'බිල්පත් $countක් යැවීමට බලා සිටී.',
      one: 'බිල්පත් 1ක් යැවීමට බලා සිටී.',
      zero: 'යැවීමට කිසිවක් නැත.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'දැන් යවන්න';

  @override
  String get syncRunning => 'යවමින්…';

  @override
  String get syncNeedsInternet => 'ඒවා යැවීමට අන්තර්ජාලයට සම්බන්ධ වන්න.';

  @override
  String get syncProblems => 'ගැටලු';

  @override
  String get syncNoProblems =>
      'ගැටලු නැත. සෑම බිල්පතක්ම server එකට ගොස් ඇත, නැතහොත් යැවීමට බලා සිටී.';

  @override
  String get syncStatusFailed => 'පිළිගත්තේ නැත';

  @override
  String get syncStatusCheck => 'පරීක්ෂා කළ යුතුයි';

  @override
  String get syncStatusWarning => 'සටහනක් සමඟ යවා ඇත';

  @override
  String get syncCheckHelp =>
      'Server එක නියමිත වේලාවට පිළිතුරු දුන්නේ නැත. වෙබ් app එකේ මෙම බිල්පත සොයන්න. එය තිබේ නම් \"Server එකේ තිබේ\" ඔබන්න. නැත්නම් \"නැවත යවන්න\" ඔබන්න.';

  @override
  String get syncWarnStock =>
      'මෙම බිල්පතේ භාණ්ඩයක තොගය බිංදුවට වඩා අඩු විය. කරුණාකර තොගය ගණන් කරන්න.';

  @override
  String get syncWarnPrice =>
      'Server එකේ මුළු මුදල පාරිභෝගිකයා ගෙවූ මුදලට වඩා වෙනස් (offline සිටියදී මිලක් වෙනස් විය).';

  @override
  String get syncSendAgain => 'නැවත යවන්න';

  @override
  String get syncOnServer => 'Server එකේ තිබේ';

  @override
  String get syncViewBill => 'බිල්පත බලන්න';

  @override
  String get syncOk => 'හරි';

  @override
  String get syncDelete => 'මකන්න';

  @override
  String get syncDeleteTitle => 'මෙම offline බිල්පත මකන්නද?';

  @override
  String syncDeleteMessage(String number) {
    return 'Server එක $number බිල්පත කිසිවිටෙක පිළිගත්තේ නැත. එය මෙම දුරකථනයෙන් සදහටම ඉවත් වේ.';
  }

  @override
  String syncServerNumber(String number) {
    return 'Server අංකය: $number';
  }

  @override
  String get logoutUnsyncedTitle => 'බිල්පත් තවම යවා නැත';

  @override
  String logoutUnsyncedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'offline බිල්පත් $countක් තවම server එකේ නැත.',
      one: 'offline බිල්පත් 1ක් තවම server එකේ නැත.',
    );
    return '$_temp0 ඒවා මෙම දුරකථනයේ රැඳී, ඔබ නැවත log in වූ විට යවනු ලැබේ.';
  }

  @override
  String get logoutUnsyncedStaff =>
      'කරුණාකර පළමුව යවන්න, නැතහොත් හිමිකරුගෙන් අසන්න.';

  @override
  String get logoutAnyway => 'කෙසේ වෙතත් ඉවත් වන්න';

  @override
  String get offlineCannotDo => 'Internet නැති නිසා මේක දැන් කරන්න බෑ.';

  @override
  String get customerSavedOffline =>
      'දුරකථනයේ සුරැකිණි. අන්තර්ජාලය ආ විට පාරිභෝගිකයා server එකට යවනු ලැබේ.';

  @override
  String get refundButton => 'මුදල් ආපසු';

  @override
  String refundTitle(String number) {
    return '$number සඳහා මුදල් ආපසු';
  }

  @override
  String get refundItems => 'ආපසු ලබා දෙන්නේ මොනවාද?';

  @override
  String get refundReason => 'හේතුව';

  @override
  String get refundReasonWrong => 'වැරදි අයිතමය';

  @override
  String get refundReasonUnhappy => 'පාරිභෝගිකයා සතුටු නැත';

  @override
  String get refundReasonNotDone => 'සේවාව කර නැත';

  @override
  String get refundReasonOther => 'වෙනත්';

  @override
  String get refundReasonHint => 'හේතුව ලියන්න';

  @override
  String get refundMethod => 'ආපසු ගෙවන ක්‍රමය';

  @override
  String get refundAmount => 'ආපසු දෙන මුදල';

  @override
  String refundLeft(String amount) {
    return 'තවමත් ආපසු දිය හැකි: $amount';
  }

  @override
  String refundConfirm(String amount) {
    return '$amount ආපසු දෙන්නද? මෙය අවලංගු කළ නොහැක.';
  }

  @override
  String get refundDone => 'මුදල් ආපසු දීම සුරැකිණි';

  @override
  String get refundTooOld =>
      'බිල්පතෙන් දින 7ක් ඇතුළත පමණක් මුදල් ආපසු දිය හැක.';

  @override
  String get refundTooMuch => 'එය තවමත් ආපසු දිය හැකි මුදලට වඩා වැඩිය.';

  @override
  String get refundNothing => 'ආපසු දීමට අවම වශයෙන් එක් අයිතමයක් තෝරන්න.';

  @override
  String get refundReasonMissing => 'කරුණාකර හේතුව ලියන්න.';

  @override
  String get refundReceiptTitle => 'මුදල් ආපසු';

  @override
  String refundOriginal(String number) {
    return 'මුල් බිල්පත $number';
  }

  @override
  String refundBy(String name) {
    return '$name විසින්';
  }

  @override
  String get refundHistory => 'මුදල් ආපසු දීම්';

  @override
  String get syncOnServerTitle => 'මෙම බිල්පත ඇත්තටම server එකේ තිබේද?';

  @override
  String syncOnServerMessage(String number, String amount, String time) {
    return 'වෙබ් app එකේ $number බිල්පත ($amount, $time) ඔබ සොයාගත්තා නම් පමණක් ඔව් ඔබන්න. එය නැවත යවනු නොලැබේ.';
  }

  @override
  String get syncYesOnServer => 'ඔව්, එය එහි තිබේ';

  @override
  String get printerTitle => 'Printer';

  @override
  String get printerSub => 'Bluetooth බිල්පත් printer (58 / 80 mm)';

  @override
  String get printerNone => 'Printer එකක් තෝරා නැත';

  @override
  String get printerChoose => 'Pair කළ printers';

  @override
  String get printerPairHelp =>
      'මුලින්ම දුරකථනයේ Bluetooth settings වල printer එක pair කරන්න, ඉන්පසු Refresh ඔබන්න.';

  @override
  String get printerNoPaired => 'Pair කළ Bluetooth උපාංග හමු නොවීය.';

  @override
  String get printerRefresh => 'Refresh';

  @override
  String get printerPaper => 'කඩදාසි පළල';

  @override
  String get printer58 => '58 mm (කුඩා)';

  @override
  String get printer80 => '80 mm (පළල)';

  @override
  String get printerAutoPrint => 'සෑම විකුණුමකටම පසු print කරන්න';

  @override
  String get printerCopies => 'පිටපත්';

  @override
  String get printerAlwaysImage => 'සැමවිටම පින්තූරයක් ලෙස print කරන්න';

  @override
  String get printerAlwaysImageSub =>
      'ඉංග්‍රීසි අකුරු වැරදියට print වේ නම් මෙය ක්‍රියාත්මක කරන්න. සිංහල සහ දෙමළ සැමවිටම පින්තූරයක් ලෙස print වේ.';

  @override
  String get printerTest => 'පරීක්ෂණ print';

  @override
  String get printerPreview => 'පෙරදසුන';

  @override
  String get printerTestText =>
      'පරීක්ෂණ print එක. මෙය කියවිය හැකි නම් printer එක හරි.';

  @override
  String get printerPreviewTitle => 'Print පෙරදසුන';

  @override
  String get printPrint => 'Print';

  @override
  String get printDone => 'Printer එකට යැව්වා';

  @override
  String get printErrNoPrinter =>
      'Printer එකක් තෝරා නැත. Settings > Printer හි තෝරන්න.';

  @override
  String get printErrPermission =>
      'Print කිරීමට Salora POS හට \"Nearby devices\" ඉඩ දෙන්න.';

  @override
  String get printErrBluetoothOff =>
      'Print කිරීමට Bluetooth ක්‍රියාත්මක කරන්න.';

  @override
  String get printErrConnect =>
      'Printer එකට සම්බන්ධ විය නොහැක. එය ක්‍රියාත්මකද, ළඟද?';

  @override
  String get printErrWrite => 'Print කිරීම නතර විය. නැවත උත්සාහ කරන්න.';

  @override
  String get printRetry => 'නැවත උත්සාහ කරන්න';

  @override
  String get pushAskTitle => 'දැනුම්දීම් ලබා ගන්නද?';

  @override
  String get pushAskMessage =>
      'අලුත් appointments, අලුත් web orders සහ අඩු තොග ගැන app එක වසා ඇති විටදී පවා Salora POS ඔබට දන්වයි. ඕනෑම වේලාවක දුරකථන settings වලින් මෙය නවත්වන්න පුළුවන්.';

  @override
  String get pushAskAllow => 'දැනුම්දීම් ඉඩ දෙන්න';

  @override
  String get pushAskLater => 'දැන් නොවේ';

  @override
  String get pushChannelAppointments => 'Appointments';

  @override
  String get pushChannelOrders => 'Web orders';

  @override
  String get pushChannelStock => 'අඩු තොග';

  @override
  String get devTestCrash => 'DEV: test crash report';

  @override
  String get devFirebaseOff =>
      'මෙම build එකේ Firebase සකසා නැත (google-services.json නැත).';
}
