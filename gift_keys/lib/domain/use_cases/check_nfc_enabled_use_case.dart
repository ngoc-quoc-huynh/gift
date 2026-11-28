import 'package:gift_keys/domain/repositories/nfc_repository.dart';

class const CheckNfcEnabledUseCase(final NfcRepository _nfcRepository) {
  Future<bool> call() => _nfcRepository.isEnabled();
}
