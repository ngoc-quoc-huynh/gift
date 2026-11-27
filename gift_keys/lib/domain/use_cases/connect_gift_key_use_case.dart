import 'package:gift_keys/domain/models/nfc_command.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';

final class ConnectGiftKeyUseCase {
  const ConnectGiftKeyUseCase(this._nfcRepository);

  final NfcRepository _nfcRepository;

  Future<bool> call({required String aid, required String password}) async =>
      await _nfcRepository.sendCommand(SelectAidCommand(aid)) &&
      await _nfcRepository.sendCommand(VerifyPinCommand(password));
}
