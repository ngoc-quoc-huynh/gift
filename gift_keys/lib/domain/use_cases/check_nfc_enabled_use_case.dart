import 'package:gift_keys/domain/repositories/nfc_repository.dart';

class CheckNfcEnabledUseCase {
  const CheckNfcEnabledUseCase(this._nfcRepository);

  final NfcRepository _nfcRepository;

  Future<bool> call() => _nfcRepository.isEnabled();
}
