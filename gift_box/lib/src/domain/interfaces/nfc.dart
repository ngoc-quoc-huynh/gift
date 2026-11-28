import 'dart:typed_data';

import 'package:gift_box/src/domain/models/nfc_status.dart';

abstract interface class NfcApi {
  const NfcApi();

  Future<bool> isEnabled();

  Stream<NfcStatus> startEmulation({
    required Uint8List aid,
    required Uint8List pin,
  });
}
