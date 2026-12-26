import 'package:gift_box/src/domain/exceptions/nfc_exception.dart';
import 'package:gift_box/src/domain/models/nfc_status.dart';

/// The NFC hardware that emulates the gift box card through HCE.
abstract interface class NfcRepository {
  /// Returns whether NFC is enabled on the device.
  ///
  /// Throws [NfcUnavailableException] if the device cannot report its state.
  Future<bool> isEnabled();

  /// Opens the phone's settings for NFC.
  ///
  /// Throws [NfcSettingsException] if they can't be opened.
  Future<void> openSettings();

  /// Emulates a card using a hexadecimal [aid] and a plain text [pin].
  ///
  /// A rejected command produces an [NfcStatus.error] value. If emulation
  /// fails or stops after too many wrong PINs, the stream reports an
  /// [NfcEmulationException] as an error.
  Stream<NfcStatus> startEmulation({required String aid, required String pin});
}
