import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/models/nfc_command.dart';

/// The NFC reader that talks to a gift box emulating its card through HCE.
abstract interface class NfcRepository {
  /// Throws [NfcUnavailableException] if the check fails.
  Future<bool> isEnabled();

  /// Emits once per connected tag; the reader runs only while listened to.
  ///
  /// Skips unsupported tags. Emits [NfcConnectionException] if a tag is lost
  /// while connecting and keeps discovering. Emits [NfcUnavailableException]
  /// if discovery fails. May also close without an error if the reader fails.
  Stream<void> watchTags();

  /// Sends [command] to the tag [watchTags] connected last and returns whether
  /// the card answered with status word `9000`.
  ///
  /// Throws [NfcConnectionException] if no tag is connected, the exchange
  /// fails, or [command] does not fit an APDU.
  Future<bool> sendCommand(NfcCommand command);
}
