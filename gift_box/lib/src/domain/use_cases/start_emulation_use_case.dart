import 'package:gift_box/src/domain/models/nfc_status.dart';
import 'package:gift_box/src/domain/repositories/nfc_repository.dart';

class const StartEmulationUseCase(final NfcRepository _nfcRepository) {
  Stream<NfcStatus> call({required String aid, required String pin}) =>
      _nfcRepository.startEmulation(aid: aid, pin: pin);
}
