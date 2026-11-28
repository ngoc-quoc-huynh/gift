import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';

void main() {
  test('toString hides the payload.', () {
    expect(
      const SelectAidCommand('F0010203040506').toString(),
      isNot(contains('F0010203040506')),
    );
    expect(
      const VerifyPinCommand('secret').toString(),
      isNot(contains('secret')),
    );
  });
}
