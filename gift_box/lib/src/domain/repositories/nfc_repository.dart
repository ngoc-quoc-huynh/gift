import 'package:gift_box/src/domain/models/nfc_status.dart';

abstract interface class NfcRepository {
  const NfcRepository();

  Future<bool> isEnabled();

  /// Emulates the gift box card for the given hex [aid] and [pin].
  Stream<NfcStatus> startEmulation({required String aid, required String pin});
}
