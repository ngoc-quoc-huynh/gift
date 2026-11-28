import 'dart:convert';

import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:nfc_manager/nfc_manager.dart';

extension ApduCommandExtension on ApduCommand {
  static ApduCommand fromDomain(NfcCommand command) => switch (command) {
    SelectAidCommand(:final data) => .selectAid(
      data.hexToBytes(),
    ),
    VerifyPinCommand(:final data) => .verifyPin(
      utf8.encode(utf8.encode(data).toHex()),
    ),
  };
}
