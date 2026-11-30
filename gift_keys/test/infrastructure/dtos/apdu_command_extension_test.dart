import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:gift_keys/infrastructure/dtos/apdu_command_extension.dart';
import 'package:nfc_manager/nfc_manager.dart';

void main() {
  group('fromDomain', () {
    test(
      'builds a SELECT command from the hex AID.',
      () => expect(
        ApduCommandExtension.fromDomain(const SelectAidCommand('F000000001')),
        ApduCommand.selectAid(
          Uint8List.fromList([0xF0, 0x00, 0x00, 0x00, 0x01]),
        ),
      ),
    );

    test(
      'encodes the PIN as hex of its UTF-8 bytes.',
      () => expect(
        // U+00E4 and "1": a non-ASCII PIN without a non-ASCII literal.
        ApduCommandExtension.fromDomain(
          VerifyPinCommand(String.fromCharCodes([0xE4, 0x31])),
        ),
        ApduCommand.verifyPin(Uint8List.fromList('C3A431'.codeUnits)),
      ),
    );
  });
}
