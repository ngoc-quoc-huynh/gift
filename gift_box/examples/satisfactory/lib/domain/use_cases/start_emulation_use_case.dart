import 'package:gift_box/domain.dart';

class const StartEmulationUseCase(final NfcRepository _nfcRepository) {
  Stream<NfcStatus> call({required String aid, required String pin}) =>
      _nfcRepository.startEmulation(aid: aid, pin: pin);
}
