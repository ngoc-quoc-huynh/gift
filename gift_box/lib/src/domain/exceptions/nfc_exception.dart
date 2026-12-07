import 'package:gift_box/src/domain/exceptions/app_exception.dart';

/// Card emulation failed or stopped, e.g. after too many wrong PINs.
final class NfcEmulationException extends AppException {
  const NfcEmulationException();
}

/// Checking whether NFC is enabled failed.
final class NfcUnavailableException extends AppException {
  const NfcUnavailableException();
}
