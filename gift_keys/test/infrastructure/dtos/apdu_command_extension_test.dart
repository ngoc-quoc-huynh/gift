import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:gift_keys/infrastructure/dtos/apdu_command_extension.dart';
import 'package:nfc_manager/nfc_manager.dart';

void main() {
  const aid = 'F000000001';
  final aidBytes = Uint8List.fromList([0xF0, 0x00, 0x00, 0x00, 0x01]);
  const password = '1234';
  final passwordBytes = Uint8List.fromList([
    0x33,
    0x31,
    0x33,
    0x32,
    0x33,
    0x33,
    0x33,
    0x34,
  ]);

  group('ApduCommandExtension', () {
    group('fromDomain', () {
      test(
        'returns correctly for SelectAidCommand.',
        () => expect(
          ApduCommandExtension.fromDomain(const SelectAidCommand(aid)),
          ApduCommand.selectAid(aidBytes),
        ),
      );

      test(
        'returns correctly for VerifyPinCommand.',
        () => expect(
          ApduCommandExtension.fromDomain(
            const VerifyPinCommand(password),
          ),
          ApduCommand.verifyPin(passwordBytes),
        ),
      );

      test(
        'encodes a non-ASCII PIN as hex of its UTF-8 bytes.',
        () => expect(
          // U+00E4 and "1": a non-ASCII PIN without a non-ASCII literal.
          ApduCommandExtension.fromDomain(
            VerifyPinCommand(String.fromCharCodes([0xE4, 0x31])),
          ),
          ApduCommand.verifyPin(Uint8List.fromList('C3A431'.codeUnits)),
        ),
      );
    });
  });
}
