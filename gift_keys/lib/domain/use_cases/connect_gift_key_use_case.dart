import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';

class const ConnectGiftKeyUseCase(final NfcRepository _nfcRepository) {
  /// Returns whether the connected gift box accepts [aid] and then [password].
  ///
  /// Sends the PIN only if the AID was accepted. Throws like
  /// [NfcRepository.sendCommand].
  Future<bool> call({required String aid, required String password}) async =>
      await _nfcRepository.sendCommand(SelectAidCommand(aid)) &&
      await _nfcRepository.sendCommand(VerifyPinCommand(password));
}
