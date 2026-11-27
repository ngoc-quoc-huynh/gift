import 'package:gift_keys/domain/models/nfc_command.dart';

abstract interface class NfcRepository {
  const NfcRepository();

  Future<bool> isEnabled();

  Stream<String> startDiscovery();

  Future<bool> sendCommand(NfcCommand nfcCommand);
}
