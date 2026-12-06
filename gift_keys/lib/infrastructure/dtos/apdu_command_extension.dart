import 'dart:convert';

import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:nfc_manager/nfc_manager.dart';

extension ApduCommandExtension on ApduCommand {
  /// Returns the APDU for [command].
  ///
  /// SELECT carries the AID bytes. VERIFY carries the PIN's UTF-8 bytes as
  /// ASCII hex. Throws [FormatException] if the AID is not hex or the PIN is
  /// too long.
  static ApduCommand fromDomain(NfcCommand command) => switch (command) {
    SelectAidCommand(:final data) => .selectAid(
      data.hexToBytes(),
    ),
    // A PIN stored before the length check could be too long.
    VerifyPinCommand(:final data) when GiftKey.isPasswordTooLong(data) =>
      throw const FormatException('PIN is too long for an APDU.'),
    VerifyPinCommand(:final data) => .verifyPin(
      utf8.encode(utf8.encode(data).toHex()),
    ),
  };
}
