import 'package:gift_keys/domain/models/nfc_command.dart';

abstract interface class NfcRepository {
  /// Throws `NfcUnavailableException` when the check fails.
  Future<bool> isEnabled();

  /// Skips tags that cannot be connected and emits `NfcUnavailableException`
  /// when discovery fails.
  Stream<String> watchTags();

  /// Returns `false` when the card rejects [command] and throws
  /// `NfcConnectionException` when the connection fails.
  Future<bool> sendCommand(NfcCommand command);
}
