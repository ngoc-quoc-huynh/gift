import 'package:gift_box/src/domain/exceptions/nfc_exception.dart';
import 'package:gift_box/src/domain/models/nfc_status.dart';

/// The NFC hardware that emulates the gift box card through HCE.
abstract interface class NfcRepository {
  /// Throws [NfcUnavailableException] when the check fails.
  Future<bool> isEnabled();

  /// Emulates the gift box card for the given hex [aid] and [pin].
  ///
  /// Emits [NfcStatus.success] for a correct PIN, [NfcStatus.error] for a wrong
  /// AID or PIN or an unsupported command, and [NfcStatus.idle] for other
  /// events. Emits an [NfcEmulationException] if emulation fails or stops, e.g.
  /// after too many wrong PINs.
  Stream<NfcStatus> startEmulation({required String aid, required String pin});
}
