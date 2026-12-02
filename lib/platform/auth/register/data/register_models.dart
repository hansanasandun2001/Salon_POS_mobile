import 'package:pos/core/data/json_read.dart';

/// Answer of register/initiate and register/resend-otp.
class RegisterCodeSent {
  const RegisterCodeSent({
    required this.sessionId,
    this.maskedEmail = '',
    this.maskedPhone = '',
    this.cooldownSeconds = 60,
    this.message = '',
  });

  final String sessionId;
  final String maskedEmail;
  final String maskedPhone;

  /// Seconds before "Resend code" may be pressed (web default 60).
  final int cooldownSeconds;
  final String message;

  factory RegisterCodeSent.fromJson(Map<String, dynamic> j) {
    final cd = J.integer(j, ['cooldown_seconds', 'cooldownSeconds']);
    return RegisterCodeSent(
      sessionId: J.str(j, ['session_id', 'sessionId']),
      maskedEmail: J.str(j, ['masked_email', 'maskedEmail']),
      maskedPhone: J.str(j, ['masked_phone', 'maskedPhone']),
      cooldownSeconds: cd > 0 ? cd : 60,
      message: J.str(j, ['message']),
    );
  }
}

/// Answer of auth/referral/validate.
class ReferralCheck {
  const ReferralCheck({
    required this.valid,
    required this.code,
    this.referrerName,
    this.rewardHint,
    this.message = '',
  });

  final bool valid;
  final String code;
  final String? referrerName;
  final String? rewardHint;
  final String message;

  factory ReferralCheck.fromJson(Map<String, dynamic> j, String asked) =>
      ReferralCheck(
        valid: J.boolean(j, ['valid']),
        code: J.str(j, ['referral_code'], asked),
        referrerName: J.strOrNull(j, ['referrer_name']),
        rewardHint: J.strOrNull(j, ['reward_hint']),
        message: J.str(j, ['message']),
      );
}

/// Answer of register/check-slug.
class SlugCheck {
  const SlugCheck({
    required this.available,
    required this.slug,
    this.message = '',
  });

  final bool available;
  final String slug;
  final String message;

  factory SlugCheck.fromJson(Map<String, dynamic> j, String asked) => SlugCheck(
    available: J.boolean(j, ['available']),
    slug: J.str(j, ['slug'], asked),
    message: J.str(j, ['message']),
  );
}

/// Owner (step 1) + salon (step 3) data sent to register/complete.
class RegisterForm {
  const RegisterForm({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    this.referralCode = '',
    this.salonName = '',
    this.slug = '',
    this.salonPhone = '',
    this.salonEmail = '',
    this.address = '',
    this.city = '',
    this.district = '',
    this.salonType = 'salon',
    this.currency = 'LKR',
    this.timezone = 'Asia/Colombo',
    this.extra = const {},
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String referralCode;
  final String salonName;
  final String slug;
  final String salonPhone;
  final String salonEmail;
  final String address;
  final String city;
  final String district;
  final String salonType;
  final String currency;
  final String timezone;

  /// Extra fields of the POS module (PosModule.registrationFields).
  final Map<String, String> extra;

  static String? _opt(String v) => v.trim().isEmpty ? null : v.trim();

  Map<String, dynamic> ownerJson() => {
    'full_name': fullName.trim(),
    'email': email.trim(),
    'phone': phone.trim(),
    'password': password,
    'referral_code': ?_opt(referralCode.toUpperCase()),
  };

  Map<String, dynamic> completeJson(String verificationToken) => {
    'verification_token': verificationToken,
    ...ownerJson(),
    'salon_name': salonName.trim(),
    'slug': ?_opt(slug),
    'salon_phone': ?_opt(salonPhone),
    'salon_email': ?_opt(salonEmail),
    'address': ?_opt(address),
    'city': ?_opt(city),
    'district': ?_opt(district),
    'salon_type': ?_opt(salonType),
    'currency': currency,
    'timezone': timezone,
    for (final e in extra.entries)
      if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
  };
}

/// Answer of register/complete (tokens + new user + new salon).
class RegisterResult {
  const RegisterResult({
    required this.accessToken,
    this.refreshToken,
    required this.userId,
    required this.email,
    this.fullName = '',
    this.role = '',
    required this.salonId,
    required this.salonName,
    this.salonSlug = '',
    this.referralCode = '',
    this.currency = 'LKR',
  });

  final String accessToken;
  final String? refreshToken;
  final String userId;
  final String email;
  final String fullName;
  final String role;
  final String salonId;
  final String salonName;
  final String salonSlug;
  final String referralCode;
  final String currency;

  factory RegisterResult.fromJson(Map<String, dynamic> j) {
    final user = J.map(j, ['user']);
    final salon = J.map(j, ['salon']);
    return RegisterResult(
      accessToken: J.str(j, ['access_token']),
      refreshToken: J.strOrNull(j, ['refresh_token']),
      userId: J.str(user, ['id'], J.str(j, ['user_id'])),
      email: J.str(user, ['email']),
      fullName: J.str(user, ['full_name']),
      role: J.str(user, ['role'], J.str(j, ['role'])),
      salonId: J.str(salon, ['id'], J.str(j, ['salon_id'])),
      salonName: J.str(salon, ['name'], J.str(j, ['salon_name'])),
      salonSlug: J.str(salon, ['slug']),
      referralCode: J.str(salon, ['referral_code']),
      currency: J.str(salon, ['currency'], 'LKR'),
    );
  }

  /// Same flat shape as the login answer, so the normal session code can
  /// read it (`Session.fromLoginResponse`). Permissions come from /auth/me.
  Map<String, dynamic> toLoginJson({String? refreshToken}) => {
    'access_token': accessToken,
    'refresh_token': refreshToken ?? this.refreshToken,
    'user_id': userId,
    'salon_id': salonId,
    'salon_name': salonName,
    'role': role,
  };
}

/// Lower-case public link name from a salon name: "Glam Hair & Beauty" →
/// "glam-hair-beauty".
String slugify(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');
