import 'package:gift_box/src/domain/exceptions/app_exception.dart';

/// Card emulation failed or stopped, e.g. after too many wrong PINs.
final class const NfcEmulationException() extends AppException;

/// Opening the NFC settings failed.
final class const NfcSettingsException() extends AppException;

/// Checking whether NFC is enabled failed.
final class const NfcUnavailableException() extends AppException;
