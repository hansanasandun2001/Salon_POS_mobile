import 'package:flutter/widgets.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';

/// The 25 districts of Sri Lanka (the web list has 18 of them; we add the
/// missing Northern / Eastern ones so every salon can pick its own).
const sriLankaDistricts = [
  'Colombo',
  'Gampaha',
  'Kalutara',
  'Kandy',
  'Matale',
  'Nuwara Eliya',
  'Galle',
  'Matara',
  'Hambantota',
  'Jaffna',
  'Kilinochchi',
  'Mannar',
  'Vavuniya',
  'Mullaitivu',
  'Batticaloa',
  'Ampara',
  'Trincomalee',
  'Kurunegala',
  'Puttalam',
  'Anuradhapura',
  'Polonnaruwa',
  'Badulla',
  'Monaragala',
  'Ratnapura',
  'Kegalle',
];

/// Everything typed during sign-up. Kept outside the step widgets so going
/// back and forth between steps never loses data.
class RegisterDraft {
  RegisterDraft({String referral = '', this.fields = const []})
    : referral = TextEditingController(text: referral.trim().toUpperCase()),
      extra = {for (final f in fields) f.key: TextEditingController()};

  final fullName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final password2 = TextEditingController();
  final TextEditingController referral;
  bool agreed = false;

  final salonName = TextEditingController();
  final slug = TextEditingController();
  final salonPhone = TextEditingController();
  final salonEmail = TextEditingController();
  final address = TextEditingController();
  final city = TextEditingController(text: 'Colombo');
  String district = 'Colombo';
  String currency = 'LKR';
  String timezone = 'Asia/Colombo';

  /// Extra fields of the POS module (salon has none today).
  final List<BusinessField> fields;
  final Map<String, TextEditingController> extra;

  List<TextEditingController> get _all => [
    fullName,
    email,
    phone,
    password,
    password2,
    referral,
    salonName,
    slug,
    salonPhone,
    salonEmail,
    address,
    city,
    ...extra.values,
  ];

  /// Something typed in step 1 (used for "Discard registration?").
  bool get hasInput =>
      [fullName, email, phone, password].any((c) => c.text.trim().isNotEmpty);

  /// Prefill salon phone / e-mail from the owner (web does the same).
  void prefillSalonContacts() {
    if (salonPhone.text.trim().isEmpty) salonPhone.text = phone.text.trim();
    if (salonEmail.text.trim().isEmpty) salonEmail.text = email.text.trim();
  }

  RegisterForm toForm() => RegisterForm(
    fullName: fullName.text,
    email: email.text,
    phone: Phone.formatCleanPhone(phone.text),
    password: password.text,
    referralCode: referral.text,
    salonName: salonName.text,
    slug: slug.text,
    salonPhone: Phone.formatCleanPhone(salonPhone.text),
    salonEmail: salonEmail.text,
    address: address.text,
    city: city.text,
    district: district,
    currency: currency,
    timezone: timezone,
    extra: {for (final e in extra.entries) e.key: e.value.text},
  );

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
  }
}
