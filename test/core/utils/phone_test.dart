import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/utils/phone.dart';

void main() {
  test('normalizePhoneKey matches the web helper', () {
    expect(Phone.normalizePhoneKey('077 123 4567'), '0771234567');
    expect(Phone.normalizePhoneKey('077-123-4567'), '0771234567');
    expect(Phone.normalizePhoneKey('+94771234567'), '0771234567');
    expect(Phone.normalizePhoneKey('94771234567'), '0771234567');
    expect(Phone.normalizePhoneKey('0094771234567'), '0771234567');
    expect(Phone.normalizePhoneKey('771234567'), '0771234567');
    expect(Phone.normalizePhoneKey(''), '');
    expect(Phone.normalizePhoneKey(null), '');
    expect(Phone.normalizePhoneKey('n/a'), 'n/a');
  });

  test('sanitizePhoneInput: digits, max 10 with 0, else 9', () {
    expect(Phone.sanitizePhoneInput('0711-415-147 99'), '0711415147');
    expect(Phone.sanitizePhoneInput('711415147123'), '711415147');
    expect(Phone.sanitizePhoneInput('abc'), '');
  });

  test('isValidSriLankanPhone', () {
    expect(Phone.isValidSriLankanPhone('0711415147'), isTrue);
    expect(Phone.isValidSriLankanPhone('711415147'), isTrue);
    expect(Phone.isValidSriLankanPhone('071141514'), isFalse);
    expect(Phone.isValidSriLankanPhone('011141514'), isFalse);
    expect(Phone.isValidSriLankanPhone('0711415147 '), isTrue);
    expect(Phone.isValidSriLankanPhone(''), isFalse);
  });

  test('sriLankanPhoneError', () {
    expect(sriLankanPhoneError(''), PhoneError.required);
    expect(sriLankanPhoneError('', required: false), isNull);
    expect(sriLankanPhoneError('123'), PhoneError.invalid);
    expect(sriLankanPhoneError('0711415147'), isNull);
  });

  test('formatCleanPhone and whatsAppNumber', () {
    expect(Phone.formatCleanPhone(' 711415147 '), '0711415147');
    expect(Phone.whatsAppNumber('0711415147'), '+94711415147');
    expect(Phone.whatsAppNumber('711415147'), '+94711415147');
    expect(Phone.whatsAppNumber('12'), '');
  });

  test('formatter turns a pasted +94 number into the local form', () {
    const f = SriLankanPhoneFormatter();
    TextEditingValue run(String s) =>
        f.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: s));
    expect(run('+94 77 123 4567').text, '0771234567');
    expect(run('07712345678').text, '0771234567');
    expect(run('77a1').text, '771');
  });
}
