import 'package:gift_keys/domain/models/nfc_command.dart';

abstract interface class NfcRepository {
  /// Throws `NfcUnavailableException` when the check fails.
  Future<bool> isEnabled();

  /// Emits once per connected tag, `NfcConnectionException` when a tag is
  /// lost while connecting, skips unsupported tags and emits
  /// `NfcUnavailableException` when discovery fails.
  Stream<void> watchTags();

  /// Returns `false` when the card rejects [command] and throws
  /// `NfcConnectionException` when the connection fails.
  Future<bool> sendCommand(NfcCommand command);
}
