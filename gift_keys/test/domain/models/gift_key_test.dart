import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';

void main() {
  test('toString hides the aid and password.', () {
    final key = GiftKey(
      id: 1,
      name: 'A',
      birthday: DateTime(2025),
      aid: 'F0010203040506',
      password: 'secret',
    );

    expect(key.toString(), isNot(contains('F0010203040506')));
    expect(key.toString(), isNot(contains('secret')));
  });

  test('isHexAid accepts only hexadecimal characters.', () {
    expect(GiftKey.isHexAid('0123456789abcdefABCDEF'), isTrue);
    expect(GiftKey.isHexAid(''), isFalse);
    expect(GiftKey.isHexAid('0g'), isFalse);
    expect(GiftKey.isHexAid('00 '), isFalse);
  });

  test('hasValidAidLength accepts an even length of 10 to 32.', () {
    expect(GiftKey.hasValidAidLength('0' * 10), isTrue);
    expect(GiftKey.hasValidAidLength('0' * 32), isTrue);
    expect(GiftKey.hasValidAidLength('0' * 8), isFalse);
    expect(GiftKey.hasValidAidLength('0' * 11), isFalse);
    expect(GiftKey.hasValidAidLength('0' * 34), isFalse);
  });

  test('isPasswordTooShort rejects fewer than 4 characters.', () {
    expect(GiftKey.isPasswordTooShort('0' * 3), isTrue);
    expect(GiftKey.isPasswordTooShort('0' * 4), isFalse);
  });

  test('isPasswordTooLong allows up to 127 bytes encoded as UTF-8.', () {
    expect(GiftKey.isPasswordTooLong('0' * 127), isFalse);
    expect(GiftKey.isPasswordTooLong('0' * 128), isTrue);
    // A 4-byte character counts as 4.
    final emoji = String.fromCharCode(0x1F600);
    expect(GiftKey.isPasswordTooLong(emoji * 31 + '000'), isFalse);
    expect(GiftKey.isPasswordTooLong(emoji * 32), isTrue);
  });
}
