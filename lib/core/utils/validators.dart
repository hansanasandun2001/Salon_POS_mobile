/// Small input checks shared by every form. Return true when the value is OK.
class Validators {
  const Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static bool email(String v) =>
      v.trim().length <= 254 && _email.hasMatch(v.trim());

  /// Sri Lanka style or international: 9-15 digits, optional leading +.
  static bool phone(String v) =>
      RegExp(r'^\+?\d{9,15}$').hasMatch(v.replaceAll(RegExp(r'[\s-]'), ''));

  /// Non-negative money / quantity typed by the user ("1,200.50" allowed).
  static bool amount(String v) {
    final n = num.tryParse(v.replaceAll(',', '').trim());
    return n != null && n >= 0 && n.isFinite;
  }

  static bool maxLength(String v, int max) => v.trim().length <= max;

  /// Same minimum as the web (login, register, reset, staff login).
  static const int minPasswordLength = 6;

  static bool password(String v) => v.length >= minPasswordLength;
}
