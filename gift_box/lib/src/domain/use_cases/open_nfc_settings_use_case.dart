import 'package:gift_box/src/domain/repositories/nfc_repository.dart';

/// Opens the phone's settings for NFC.
class const OpenNfcSettingsUseCase(final NfcRepository _nfcRepository) {
  Future<void> call() => _nfcRepository.openSettings();
}
