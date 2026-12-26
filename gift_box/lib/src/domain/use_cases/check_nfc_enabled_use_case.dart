import 'package:gift_box/src/domain/repositories/nfc_repository.dart';

/// Checks whether NFC is turned on.
class const CheckNfcEnabledUseCase(final NfcRepository _nfcRepository) {
  Future<bool> call() => _nfcRepository.isEnabled();
}
