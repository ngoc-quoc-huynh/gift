import 'package:gift_box/domain.dart';

class StartEmulationUseCase {
  const StartEmulationUseCase(this._nfcRepository);

  final NfcRepository _nfcRepository;

  Stream<NfcStatus> call({required String aid, required String pin}) =>
      _nfcRepository.startEmulation(aid: aid, pin: pin);
}
