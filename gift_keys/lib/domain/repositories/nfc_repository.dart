import 'package:gift_keys/domain/models/nfc_command.dart';

abstract interface class NfcRepository {
  Future<bool> isEnabled();

  Stream<String> watchTags();

  /// Returns `false` when the card rejects [command] and throws
  /// `NfcConnectionException` when the connection fails.
  Future<bool> sendCommand(NfcCommand command);
}
