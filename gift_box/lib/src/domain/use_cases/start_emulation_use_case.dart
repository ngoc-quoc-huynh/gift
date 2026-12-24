import 'package:gift_box/src/domain/models/nfc_status.dart';
import 'package:gift_box/src/domain/repositories/nfc_repository.dart';

/// Card emulation for unlocking a gift with an NFC reader.
class const StartEmulationUseCase(final NfcRepository _nfcRepository) {
  /// Streams card events for the hexadecimal [aid] and plain text [pin].
  ///
  /// See [NfcRepository.startEmulation] for error handling.
  Stream<NfcStatus> call({required String aid, required String pin}) =>
      _nfcRepository.startEmulation(aid: aid, pin: pin);
}
