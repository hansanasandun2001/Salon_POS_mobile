import 'package:flutter/services.dart';

/// Sri Lankan phone rules, same as the web `phone.helper.ts`.
/// "077 123 4567", "077-123-4567", "+94771234567" and "94771234567" are the
/// same number; [normalizePhoneKey] turns all of them into "0771234567".
class Phone {
  const Phone._();

  static final _nonDigit = RegExp(r'\D');

  static String digits(String? raw) => (raw ?? '').replaceAll(_nonDigit, '');

  static final _letter = RegExp(r'[^\d\s+\-()]');

  /// Minimum digits before a search query is matched against phone numbers.
  static const minSearchDigits = 6;

  /// True when a search query looks like a phone number: at least
  /// [minSearchDigits] digits and nothing but digits, spaces, `+ - ( )`.
  /// "ORD-001", "INV-2026-0004" or "APT-020" are NOT phone queries, so they
  /// never match a phone that happens to contain "001".
  static bool isPhoneQuery(String? query) {
    final q = (query ?? '').trim();
    return !_letter.hasMatch(q) && digits(q).length >= minSearchDigits;
  }

  /// Canonical key used to compare and to send to the API.
  static String normalizePhoneKey(String? phone) {
    final trimmed = (phone ?? '').trim();
    if (trimmed.isEmpty) return '';
    final d = digits(trimmed);
    if (d.isEmpty) return trimmed.toLowerCase();
    if (d.startsWith('94') && d.length == 11) return '0${d.substring(2)}';
    if (d.startsWith('0094') && d.length == 13) return '0${d.substring(4)}';
    if (!d.startsWith('0') && d.length == 9) return '0$d';
    return d;
  }

  /// Live input: digits only, max 10 when it starts with 0, else max 9.
  static String sanitizePhoneInput(String raw) {
    final d = digits(raw);
    if (d.isEmpty) return '';
    final max = d.startsWith('0') ? 10 : 9;
    return d.length > max ? d.substring(0, max) : d;
  }

  /// 0XXXXXXXXX (10 digits) or XXXXXXXXX (9 digits, not starting with 0).
  static bool isValidSriLankanPhone(String? phone) {
    final d = digits((phone ?? '').trim());
    return RegExp(r'^0\d{9}$').hasMatch(d) ||
        RegExp(r'^[1-9]\d{8}$').hasMatch(d);
  }

  /// Number cleaned before it is sent to the backend.
  static String formatCleanPhone(String? phone) {
    final key = normalizePhoneKey(phone);
    return key.isNotEmpty ? key : (phone ?? '').trim();
  }

  /// WhatsApp / international form: "+94" + the number without leading 0.
  /// Empty when the number is not a valid Sri Lankan number.
  static String whatsAppNumber(String? phone) {
    if (!isValidSriLankanPhone(phone)) return '';
    return '+94${normalizePhoneKey(phone).substring(1)}';
  }
}

/// Error kinds for [sriLankanPhoneError]; the screen maps them to ARB text.
enum PhoneError { required, invalid }

/// `null` when OK. Empty + not [required] is OK.
PhoneError? sriLankanPhoneError(String? phone, {bool required = true}) {
  final t = (phone ?? '').trim();
  if (t.isEmpty) return required ? PhoneError.required : null;
  return Phone.isValidSriLankanPhone(t) ? null : PhoneError.invalid;
}

/// Text input formatter that applies [Phone.sanitizePhoneInput] while typing
/// or pasting. A pasted "+94 77 123 4567" becomes "0771234567".
class SriLankanPhoneFormatter extends TextInputFormatter {
  const SriLankanPhoneFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    final d = Phone.digits(text);
    // A pasted international number (+94 / 0094) becomes the local 0… form.
    if ((d.startsWith('94') && d.length == 11) ||
        (d.startsWith('0094') && d.length == 13)) {
      text = Phone.normalizePhoneKey(d);
    }
    final clean = Phone.sanitizePhoneInput(text);
    return TextEditingValue(
      text: clean,
      selection: TextSelection.collapsed(offset: clean.length),
    );
  }
}
